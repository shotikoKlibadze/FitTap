import Foundation
import HealthKit
import Observation
import OSLog

/// The workout happening now on the Watch. It records it as a HealthKit
/// workout session (heart rate, calories, time, the Activity rings),
/// mirrors that session to the iPhone, and keeps the two in step: every set
/// checked and every rating here is sent to the phone, and the phone's are
/// applied here. One instance for the app, made by `WatchAppDelegate`.
///
/// A workout starts here (Start on Home) or on the iPhone, which launches
/// this app with a workout configuration and then sends the workout itself.
/// Without HealthKit permission, or without a phone in range, the session
/// still runs; it just records nothing, or syncs nothing until the end.
/// At the end the result also goes the old way, through `WatchStore`, so the
/// phone saves it even if the live link was down; the phone ignores a
/// second copy.
@MainActor
@Observable
final class WatchWorkoutManager: NSObject {
    /// The workout on screen; non-nil shows the session over Home.
    private(set) var workout: LiveWorkoutSnapshot?
    /// Beats per minute, the latest reading.
    private(set) var heartRate: Double?
    /// Active kilocalories so far.
    private(set) var activeEnergy: Double?
    /// Metres covered so far; only a run or a walk measures it.
    private(set) var distance: Double?
    /// Metres per second now; only a run measures it.
    private(set) var speed: Double?
    /// Where heart-rate zones 2, 3, 4… begin, in beats per minute: the
    /// zones set in Health, read once recording begins.
    private(set) var zoneBounds: [Double]?

    @ObservationIgnored private let store: WatchStore
    @ObservationIgnored private let healthStore = HKHealthStore()
    @ObservationIgnored private var session: HKWorkoutSession?
    @ObservationIgnored private var builder: HKLiveWorkoutBuilder?
    /// The latest start from the phone, so only its own wait can drop it.
    @ObservationIgnored private var phoneStart: UUID?
    /// Started here and not yet answered by the phone, whose first snapshot
    /// swaps in its own ids.
    @ObservationIgnored private var awaitsPhoneIDs = false
    /// The workout to save once the recording reports stopped, and its end.
    @ObservationIgnored private var pendingSave: (workout: LiveWorkoutSnapshot, endedAt: Date)?
    /// State changes, handled one at a time and in order: HealthKit reports
    /// them on a background queue, and the work after each one awaits.
    @ObservationIgnored private let stateChanges = AsyncStream.makeStream(of: (HKWorkoutSessionState, Date).self)
    /// Messages from the phone, applied in the order they arrived.
    @ObservationIgnored private let inbox = AsyncStream.makeStream(of: LiveWorkoutMessage.self)
    /// Messages for the phone, sent one at a time so they arrive in order.
    /// The last message on its way, so the next one waits for it and they
    /// arrive in order.
    @ObservationIgnored private var lastSend: Task<Void, Never>?

    /// Filter the Xcode console on "LiveWorkout" to follow a workout.
    private let log = Logger(subsystem: "FitTap", category: "LiveWorkout")

    private let shareTypes: Set<HKSampleType> = [.workoutType(), HKQuantityType(.heartRate), HKQuantityType(.activeEnergyBurned)]
    /// Distance and speed are only read: the Watch measures them itself
    /// during a run, and they are saved as part of the workout.
    private let readTypes: Set<HKObjectType> = [
        .workoutType(),
        HKQuantityType(.heartRate),
        HKQuantityType(.activeEnergyBurned),
        HKQuantityType(.distanceWalkingRunning),
        HKQuantityType(.runningSpeed),
    ]

    init(store: WatchStore) {
        self.store = store
        super.init()
        Task { [weak self, stream = stateChanges.stream] in
            for await (state, date) in stream {
                await self?.handle(state, at: date)
            }
        }
        Task { [weak self, stream = inbox.stream] in
            for await message in stream {
                self?.receive(message)
            }
        }
    }

    // MARK: - Starting

    /// Start on Home: the workout shows at once, recording begins, and the
    /// phone is told which planned session this is.
    func start(_ planned: WatchWorkout) {
        guard workout == nil, session == nil else {
            log.error("start ignored: a workout or its recording is still running")
            return
        }
        log.info("start \(planned.id) on the Watch")
        workout = LiveWorkoutSnapshot(
            sessionID: planned.id,
            name: planned.name,
            color: planned.color,
            startedAt: .now,
            exercises: planned.exercises,
        )
        awaitsPhoneIDs = true
        Task {
            await beginRecording(Self.strengthConfiguration, announcing: planned.id)
            // The first `start` can be lost while the link comes up: repeat
            // it until the phone answers. Without an answer the workout
            // simply runs here and goes to the phone at the end.
            for _ in 0..<Self.askCount {
                try? await Task.sleep(for: Self.askInterval)
                guard awaitsPhoneIDs, workout?.sessionID == planned.id, session != nil else { return }
                send(.start(sessionID: planned.id))
            }
        }
    }

    /// Asking the phone again: every 2 seconds, 10 times.
    private static let askInterval: Duration = .seconds(2)
    private static let askCount = 10

    /// The iPhone started a workout and launched this app for it. Recording
    /// begins; the workout shows once the phone's snapshot arrives.
    func startFromPhone(_ configuration: HKWorkoutConfiguration) {
        guard workout == nil else {
            log.error("start from the phone ignored: a workout is on screen")
            return
        }
        // An earlier start from the phone that never got its workout:
        // replace it instead of being blocked by it.
        if session != nil {
            log.info("dropping an earlier start from the phone that never got its workout")
            discard()
        }
        log.info("start from the phone")
        let attempt = UUID()
        phoneStart = attempt
        Task {
            await beginRecording(configuration, announcing: nil)
            // The phone's snapshot can be lost while the link comes up: ask
            // for it until it arrives. A later start from the phone has its
            // own asking.
            for _ in 0..<Self.askCount {
                guard phoneStart == attempt, workout == nil, session != nil else { return }
                send(.sendWorkout)
                try? await Task.sleep(for: Self.askInterval)
            }
            // Still nothing on screen: the phone dropped the workout.
            guard phoneStart == attempt, workout == nil, session != nil else { return }
            log.error("the phone never sent the workout: dropping the recording")
            discard()
        }
    }

    private static var strengthConfiguration: HKWorkoutConfiguration {
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .traditionalStrengthTraining
        configuration.locationType = .indoor
        return configuration
    }

    /// Opens the HealthKit session, mirrors it to the phone (if it's near),
    /// and starts collecting. Without permission nothing is recorded and
    /// the workout simply runs on its own.
    private func beginRecording(_ configuration: HKWorkoutConfiguration, announcing sessionID: UUID?) async {
        do {
            try await healthStore.requestAuthorization(toShare: shareTypes, read: readTypes)
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            let builder = session.associatedWorkoutBuilder()
            session.delegate = self
            builder.delegate = self
            builder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
            self.session = session
            self.builder = builder
            // No phone in range: carry on unmirrored; the result goes at the end.
            do {
                try await session.startMirroringToCompanionDevice()
                log.info("mirroring to the phone")
            } catch {
                log.error("mirroring failed: \(error.localizedDescription)")
            }
            let start = Date.now
            session.startActivity(with: start)
            try await builder.beginCollection(at: start)
            zoneBounds = (try? await builder.zoneConfiguration(for: HKQuantityType(.heartRate)))?.lowerBounds
            guard let sessionID else { return }
            // Cancelled while recording was starting.
            guard workout?.sessionID == sessionID else { return discard() }
            send(.start(sessionID: sessionID))
        } catch {
            // No HealthKit: nothing to record or mirror.
            log.error("recording failed: \(error.localizedDescription)")
        }
    }

    // MARK: - Working out

    /// A set was checked, failed or unchecked here. The exercise's rating
    /// goes once it no longer asks for one (a set failed or unchecked).
    func setState(of setID: UUID, to state: WatchSessionResult.SetState) {
        guard var workout else { return }
        workout.states[setID] = state == .open ? nil : state
        send(.setChanged(setID: setID, state: state))
        if let exercise = workout.exercises.first(where: { $0.sets.contains { $0.id == setID } }),
           workout.efforts[exercise.id] != nil,
           !exercise.sets.allSatisfy({ workout.state(ofSet: $0.id) == .done }) {
            workout.efforts[exercise.id] = nil
            send(.effort(exerciseID: exercise.id, effort: nil))
        }
        self.workout = workout
    }

    func setEffort(of exerciseID: UUID, to effort: String?) {
        workout?.efforts[exerciseID] = effort
        send(.effort(exerciseID: exerciseID, effort: effort))
    }

    // MARK: - Ending

    /// Finish: the session closes, the phone is told, and the recording is
    /// saved to Health. The result also goes to the phone the old way.
    func finish() {
        guard let workout else { return }
        let endedAt = Date.now
        send(.finish(endedAt: endedAt))
        end(saving: workout, at: endedAt)
    }

    /// Cancel, or the system's ✕: the session closes, the phone is told, and
    /// the recording is thrown away. Nothing is saved.
    func cancel() {
        guard workout != nil else { return }
        send(.cancel)
        discard()
    }

    private func end(saving snapshot: LiveWorkoutSnapshot, at endedAt: Date) {
        workout = nil
        store.markFinished(snapshot.sessionID)
        guard let session else {
            store.finish(snapshot.result(endedAt: endedAt, healthKitWorkoutID: nil))
            return
        }
        pendingSave = (snapshot, endedAt)
        session.stopActivity(with: endedAt)
    }

    private func discard() {
        workout = nil
        builder?.discardWorkout()
        session?.end()
        clearRecording()
    }

    /// Recording stopped: finish and save the workout, tell the phone its
    /// id, then close the session. The order matters: the session must
    /// still be open to send. Stopped from elsewhere (the system, or the
    /// phone's controls), it saves what's on screen.
    private func handle(_ state: HKWorkoutSessionState, at date: Date) async {
        switch state {
        case .stopped:
            guard let builder, let session else { return }
            guard let save = pendingSave ?? workout.map({ (workout: $0, endedAt: date) }) else {
                return session.end()
            }
            let snapshot = save.workout
            let endedAt = save.endedAt
            pendingSave = nil
            if workout != nil {
                workout = nil
                store.markFinished(snapshot.sessionID)
            }
            var savedID: UUID?
            do {
                try await builder.endCollection(at: date)
                savedID = try await builder.finishWorkout()?.uuid
            } catch {
                savedID = nil
            }
            if let savedID {
                send(.saved(healthKitWorkoutID: savedID))
            }
            store.finish(snapshot.result(endedAt: endedAt, healthKitWorkoutID: savedID))
            session.end()
        case .ended:
            log.info("session ended")
            clearRecording()
        default:
            break
        }
    }

    private func clearRecording() {
        session = nil
        builder = nil
        pendingSave = nil
        heartRate = nil
        activeEnergy = nil
        distance = nil
        speed = nil
        zoneBounds = nil
        awaitsPhoneIDs = false
    }

    // MARK: - Messages

    /// Sends on the session open now: one that closes before the message's
    /// turn still gets it, instead of whatever session comes next.
    private func send(_ message: LiveWorkoutMessage) {
        guard let session, let data = message.data else { return }
        let isStats = if case .stats = message { true } else { false }
        let previous = lastSend
        lastSend = Task { [log] in
            await previous?.value
            // Queued before the recording ended: nothing to send it on.
            guard session.state != .ended else { return }
            do {
                try await session.sendToRemoteWorkoutSession(data: data)
                if !isStats { log.info("sent \(message.name)") }
            } catch {
                log.error("sending \(message.name) failed: \(error.localizedDescription)")
            }
        }
    }

    private func receive(_ message: LiveWorkoutMessage) {
        log.info("received \(message.name)")
        switch message {
        case .whichWorkout:
            // Started here and still waiting for the phone: say which one.
            guard let workout, awaitsPhoneIDs else { return }
            send(.start(sessionID: workout.sessionID))
        case .snapshot(let snapshot):
            apply(snapshot)
        case .setChanged(let setID, let state):
            workout?.states[setID] = state == .open ? nil : state
        case .effort(let exerciseID, let effort):
            workout?.efforts[exerciseID] = effort
        case .finish(let endedAt):
            guard let workout else { return }
            end(saving: workout, at: endedAt)
        case .cancel:
            // Also before the phone's snapshot came: nothing on screen yet,
            // but recording already.
            discard()
        case .start, .stats, .saved, .sendWorkout:
            break
        }
    }

    /// The phone's view of the workout. The first one after a start here
    /// brings the phone's ids: what was checked meanwhile carries over by
    /// position (nothing could be reordered yet) and is sent back. After
    /// that, the phone's copy wins: it already has every message from here.
    private func apply(_ snapshot: LiveWorkoutSnapshot) {
        guard let current = workout else {
            workout = snapshot
            return
        }
        guard snapshot.sessionID == current.sessionID else { return }
        guard awaitsPhoneIDs else {
            workout = snapshot
            return
        }
        awaitsPhoneIDs = false
        var merged = snapshot
        for (old, new) in zip(current.exercises, snapshot.exercises) {
            for (oldSet, newSet) in zip(old.sets, new.sets) {
                let state = current.state(ofSet: oldSet.id)
                guard state != .open, merged.state(ofSet: newSet.id) == .open else { continue }
                merged.states[newSet.id] = state
                send(.setChanged(setID: newSet.id, state: state))
            }
            if let effort = current.efforts[old.id], merged.efforts[new.id] == nil {
                merged.efforts[new.id] = effort
                send(.effort(exerciseID: new.id, effort: effort))
            }
        }
        workout = merged
    }

    /// Readings go to the phone only once the workout is linked: before the
    /// phone's snapshot, it isn't listening for them yet.
    private func update(heartRate: Double?, activeEnergy: Double?, distance: Double?, speed: Double?) {
        if let heartRate { self.heartRate = heartRate }
        if let activeEnergy { self.activeEnergy = activeEnergy }
        if let distance { self.distance = distance }
        if let speed { self.speed = speed }
        guard workout != nil, !awaitsPhoneIDs else { return }
        send(.stats(
            heartRate: self.heartRate,
            activeEnergy: self.activeEnergy,
            distance: self.distance,
            speed: self.speed,
            zoneBounds: zoneBounds,
        ))
    }
}

// HealthKit calls these on a background queue: hop to the main actor.
extension WatchWorkoutManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        stateChanges.continuation.yield((toState, date))
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: any Error) {}

    /// The phone went out of range: carry on alone.
    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didDisconnectFromRemoteDeviceWithError error: (any Error)?) {}

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]) {
        for message in data.compactMap(LiveWorkoutMessage.init(data:)) {
            inbox.continuation.yield(message)
        }
    }
}

extension WatchWorkoutManager: HKLiveWorkoutBuilderDelegate {
    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let beats = HKUnit.count().unitDivided(by: .minute())
        let heartRate = collectedTypes.contains(HKQuantityType(.heartRate))
            ? workoutBuilder.statistics(for: HKQuantityType(.heartRate))?.mostRecentQuantity()?.doubleValue(for: beats)
            : nil
        let activeEnergy = collectedTypes.contains(HKQuantityType(.activeEnergyBurned))
            ? workoutBuilder.statistics(for: HKQuantityType(.activeEnergyBurned))?.sumQuantity()?.doubleValue(for: .kilocalorie())
            : nil
        let distance = collectedTypes.contains(HKQuantityType(.distanceWalkingRunning))
            ? workoutBuilder.statistics(for: HKQuantityType(.distanceWalkingRunning))?.sumQuantity()?.doubleValue(for: .meter())
            : nil
        let speed = collectedTypes.contains(HKQuantityType(.runningSpeed))
            ? workoutBuilder.statistics(for: HKQuantityType(.runningSpeed))?.mostRecentQuantity()?.doubleValue(for: .meter().unitDivided(by: .second()))
            : nil
        guard heartRate != nil || activeEnergy != nil || distance != nil || speed != nil else { return }
        Task { @MainActor in
            self.update(heartRate: heartRate, activeEnergy: activeEnergy, distance: distance, speed: speed)
        }
    }

    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}
}
