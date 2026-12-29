import FactoryKit
import Foundation
import HealthKit
import Observation
import OSLog
import SwiftUI
import WatchConnectivity

/// The workout happening now, on the iPhone's side. With a Watch, the Watch
/// records it (heart rate, calories, the Activity rings) and mirrors its
/// HealthKit session here; without one, this records its own session, with
/// heart rate from AirPods Pro 3 or a chest strap if there is one. Either
/// way it publishes the live readings for the session screens: heart rate
/// and calories always, and on a run the distance, the speed and where the
/// heart-rate zones begin. One instance for the app
/// (`Container.liveWorkoutManager`), started at launch so the Watch can
/// reach it even in the background.
///
/// While mirrored, it keeps the two devices in step. It follows the
/// session in the store and sends the Watch every change made here (a set,
/// a rating, an exercise added or reordered, Finish, ending early), and it
/// writes what the Watch sends into the store. The store stays the one
/// place sets are saved; screens see the Watch's taps because the store
/// changes.
@MainActor
@Observable
final class LiveWorkoutManager: NSObject {
    /// The FitTap session being worked through live, if any.
    private(set) var sessionID: UUID?
    /// Beats per minute, the latest reading.
    private(set) var heartRate: Double?
    /// Active kilocalories so far.
    private(set) var activeEnergy: Double?
    /// Metres covered so far. Only the Watch measures it, on a run or a
    /// walk: a phone standing on the treadmill doesn't move.
    private(set) var distance: Double?
    /// Metres per second now, from the Watch on a run.
    private(set) var speed: Double?
    /// Where heart-rate zones 2, 3, 4… begin, in beats per minute: the
    /// zones set in Health, as the recording device reads them. Nil until
    /// it reports them, or when Health has none.
    private(set) var heartRateZoneBounds: [Double]?

    @ObservationIgnored @Injected(\.workoutSessionStore) private var sessionStore
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore
    @ObservationIgnored @Injected(\.healthKitManager) private var healthKit

    /// The Watch's session mirrored here, or this phone's own.
    @ObservationIgnored private var session: HKWorkoutSession?
    /// Only when this phone records the workout itself.
    @ObservationIgnored private var builder: HKLiveWorkoutBuilder?
    /// The workout as the Watch last heard it, to send only what changed.
    @ObservationIgnored private var lastSent: LiveWorkoutSnapshot?
    /// Follows the live session in the store.
    @ObservationIgnored private var following: Task<Void, Never>?
    /// Gives up on the Watch and records here instead.
    @ObservationIgnored private var waitingForWatch: Task<Void, Never>?
    /// The session that finished and waits for its Health workout's id.
    @ObservationIgnored private var awaitingSave: UUID?
    /// The Watch was asked to record a workout that ended before it
    /// answered: when it does, it's told to drop it.
    @ObservationIgnored private var dropsNextMirror = false
    /// This phone's own recording ends once its session reports stopped.
    @ObservationIgnored private var pendingSave: (sessionID: UUID, endedAt: Date)?
    @ObservationIgnored private let stateChanges = AsyncStream.makeStream(of: (HKWorkoutSessionState, Date).self)
    @ObservationIgnored private let inbox = AsyncStream.makeStream(of: LiveWorkoutMessage.self)
    /// The last message on its way, so the next one waits for it and they
    /// arrive in order.
    @ObservationIgnored private var lastSend: Task<Void, Never>?

    private var isStarted = false
    /// Filter the Xcode console on "LiveWorkout" to follow a workout.
    private let log = Logger(subsystem: "FitTap", category: "LiveWorkout")
    /// How long to wait for the Watch to answer before recording here. A
    /// Watch app launched cold, asking for Health permission the first
    /// time, can take well over 8 seconds.
    private static let watchTimeout: Duration = .seconds(15)

    private var healthStore: HKHealthStore {
        healthKit.healthStore
    }

    /// Lets the Watch hand over a workout it mirrors, which can happen while
    /// this app is in the background. Call at every launch. Safe to call
    /// more than once.
    func start() {
        guard !isStarted else { return }
        isStarted = true
        healthStore.workoutSessionMirroringStartHandler = { [weak self] mirrored in
            Task { @MainActor [weak self] in self?.adopt(mirrored) }
        }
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
        recoverLeftoverSession()
    }

    // MARK: - Recovering

    /// A recording this phone started outlives the app: if the app was
    /// closed mid-workout (or stopped from Xcode), iOS keeps the HealthKit
    /// session running, shows the workout icon in the Dynamic Island, and
    /// relaunches the app to take it back. Without this, nothing owns that
    /// session and the icon stays until the phone restarts.
    ///
    /// When a workout is still going in the store, the recording is picked
    /// up again and carries on. When none is, the recording belongs to
    /// nothing: it is thrown away and the session ended.
    private func recoverLeftoverSession() {
        healthStore.recoverActiveWorkoutSession { [weak self] recovered, error in
            nonisolated(unsafe) let recovered = recovered
            Task { @MainActor [weak self] in
                guard let self else { return }
                guard let recovered else {
                    if let error { self.log.info("recover: nothing to recover (\(error.localizedDescription))") }
                    return
                }
                self.recover(recovered)
            }
        }
    }

    private func recover(_ recovered: HKWorkoutSession) {
        let builder = recovered.associatedWorkoutBuilder()
        let live = sessionStore.sessions.first { $0.startedAt != nil && $0.endedAt == nil }
        guard let live, session == nil, sessionID == nil || sessionID == live.id else {
            log.info("recover: a leftover recording with no workout going on, ending it")
            builder.discardWorkout()
            recovered.end()
            return
        }
        log.info("recover: picking up the recording of \(live.id)")
        recovered.delegate = self
        builder.delegate = self
        builder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: recovered.workoutConfiguration)
        session = recovered
        self.builder = builder
        if sessionID == nil {
            sessionID = live.id
            follow(live.id)
        }
    }

    // MARK: - Starting

    /// The session screen opened for a started session. If the Watch is
    /// already recording it (started there), nothing changes. Otherwise the
    /// Watch app is launched to record it, and if it doesn't answer, this
    /// phone records it. Health permission is asked the first time.
    func begin(sessionID: UUID) {
        guard self.sessionID == nil else {
            log.info("begin \(sessionID): already live for \(self.sessionID?.uuidString ?? "-")")
            return
        }
        guard let current = sessionStore.session(id: sessionID), current.startedAt != nil, current.endedAt == nil else {
            log.error("begin \(sessionID) ignored: not started, or already finished")
            return
        }
        // A link left from an earlier workout that never reported its end
        // mustn't block this one. A recording still saving stays.
        if session != nil, builder == nil, awaitingSave == nil {
            log.info("begin: dropping a stale mirrored session")
            session = nil
        }
        guard session == nil else {
            log.info("begin \(sessionID): an earlier recording is still saving")
            return
        }
        log.info("begin \(sessionID)")
        self.sessionID = sessionID
        follow(sessionID)
        let configuration = configuration(for: current.workout)
        Task {
            await healthKit.requestAuthorization()
            guard self.sessionID == sessionID else { return }
            guard Self.hasWatchApp else {
                log.info("no Watch app: recording on the phone")
                return await recordOnPhone(configuration, for: sessionID)
            }
            do {
                try await healthStore.startWatchApp(toHandle: configuration)
                log.info("startWatchApp succeeded, waiting for the Watch")
            } catch {
                log.error("startWatchApp failed: \(error.localizedDescription); recording on the phone")
                return await recordOnPhone(configuration, for: sessionID)
            }
            waitingForWatch = Task {
                try? await Task.sleep(for: Self.watchTimeout)
                guard !Task.isCancelled, self.session == nil, self.sessionID == sessionID else { return }
                self.log.info("the Watch didn't answer: recording on the phone")
                await self.recordOnPhone(configuration, for: sessionID)
            }
        }
    }

    private static var hasWatchApp: Bool {
        WCSession.isSupported()
            && WCSession.default.activationState == .activated
            && WCSession.default.isPaired
            && WCSession.default.isWatchAppInstalled
    }

    /// What Health records the workout as: strength training, or for a
    /// cardio workout a run, a walk or mixed cardio, going by its first
    /// exercise (`WorkoutTemplate.healthActivity(catalog:)`). The type
    /// matters beyond the label: only a run or a walk makes the Watch
    /// measure distance and speed. Always indoor for now, so a run is a
    /// treadmill run and no GPS is used.
    private func configuration(for workout: WorkoutTemplate) -> HKWorkoutConfiguration {
        let catalog = Dictionary(exerciseStore.exercises.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = workout.healthActivity(catalog: catalog)
        configuration.locationType = .indoor
        return configuration
    }

    /// The Watch started mirroring: a workout started on the phone that the
    /// Watch now records, or one started on the Watch, whose `start`
    /// message follows.
    private func adopt(_ mirrored: HKWorkoutSession) {
        // Already recording here: the Watch answered too late. Tell it to
        // drop its copy so only one is saved.
        guard builder == nil, !dropsNextMirror else {
            log.info("adopt: a late mirrored session, told to cancel")
            dropsNextMirror = false
            if let data = LiveWorkoutMessage.cancel.data {
                Task { try? await mirrored.sendToRemoteWorkoutSession(data: data) }
            }
            return
        }
        waitingForWatch?.cancel()
        waitingForWatch = nil
        session = mirrored
        mirrored.delegate = self
        guard let sessionID, let current = sessionStore.session(id: sessionID) else {
            // Started on the Watch: ask which workout, in case its `start`
            // came before this app was listening.
            log.info("adopt: mirrored session from the Watch, asking which workout")
            send(.whichWorkout)
            return
        }
        log.info("adopt: the Watch is recording \(sessionID)")
        lastSent = nil
        sendChanges(in: current)
    }

    /// No Watch: this phone records the workout.
    private func recordOnPhone(_ configuration: HKWorkoutConfiguration, for sessionID: UUID) async {
        do {
            let session = try HKWorkoutSession(healthStore: healthStore, configuration: configuration)
            let builder = session.associatedWorkoutBuilder()
            session.delegate = self
            builder.delegate = self
            builder.dataSource = HKLiveWorkoutDataSource(healthStore: healthStore, workoutConfiguration: configuration)
            self.session = session
            self.builder = builder
            session.prepare()
            let start = Date.now
            session.startActivity(with: start)
            try await builder.beginCollection(at: start)
            log.info("recording on the phone")
            heartRateZoneBounds = (try? await builder.zoneConfiguration(for: HKQuantityType(.heartRate)))?.lowerBounds
        } catch {
            // No HealthKit: the workout runs without recording.
            log.error("phone recording failed: \(error.localizedDescription)")
            session = nil
            builder = nil
        }
    }

    // MARK: - Following the store

    /// Watches the live session in the store and passes every change on.
    private func follow(_ sessionID: UUID) {
        following?.cancel()
        let sessionStore = sessionStore
        following = Task { [weak self] in
            let changes = Observations { @MainActor in sessionStore.session(id: sessionID) }
            for await session in changes {
                guard !Task.isCancelled else { return }
                self?.storeChanged(session, id: sessionID)
            }
        }
    }

    /// The live session changed here, or the Watch's change was written. A
    /// session gone or back to not started was ended early; one with an end
    /// was finished. Anything else goes to the Watch if it's new to it.
    private func storeChanged(_ current: WorkoutSession?, id: UUID) {
        guard sessionID == id else { return }
        guard let current, current.startedAt != nil else {
            send(.cancel)
            endLink(discardingRecording: true)
            return
        }
        if let endedAt = current.endedAt {
            finishRecording(sessionID: id, at: endedAt)
            return
        }
        sendChanges(in: current)
    }

    /// Sends the Watch what changed since it last heard: the whole workout
    /// when exercises or sets were added, removed or reordered, otherwise
    /// each set or rating that changed.
    private func sendChanges(in current: WorkoutSession) {
        guard isMirrored else { return }
        let snapshot = snapshot(of: current)
        defer { lastSent = snapshot }
        guard let lastSent, lastSent.layout == snapshot.layout else {
            return send(.snapshot(snapshot))
        }
        for setID in snapshot.layout.flatMap({ $0.dropFirst() }) where snapshot.state(ofSet: setID) != lastSent.state(ofSet: setID) {
            send(.setChanged(setID: setID, state: snapshot.state(ofSet: setID)))
        }
        for exercise in snapshot.exercises where snapshot.efforts[exercise.id] != lastSent.efforts[exercise.id] {
            send(.effort(exerciseID: exercise.id, effort: snapshot.efforts[exercise.id]))
        }
    }

    private func snapshot(of session: WorkoutSession) -> LiveWorkoutSnapshot {
        let catalog = Dictionary(exerciseStore.exercises.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        var darkMode = EnvironmentValues()
        darkMode.colorScheme = .dark
        var snapshot = LiveWorkoutSnapshot(
            sessionID: session.id,
            name: session.workout.name,
            color: session.workout.color.color.resolve(in: darkMode),
            startedAt: session.startedAt ?? .now,
            exercises: WatchSyncManager.watchExercises(of: session.workout, catalog: catalog),
        )
        for entry in session.workout.exercises {
            for set in entry.sets where set.loggedAt != nil {
                snapshot.states[set.id] = set.failed ? .failed : .done
            }
            snapshot.efforts[entry.id] = entry.effort?.rawValue
        }
        return snapshot
    }

    // MARK: - Messages from the Watch

    private func receive(_ message: LiveWorkoutMessage) {
        if case .stats = message {
            if heartRate == nil, activeEnergy == nil { log.info("received first stats") }
        } else {
            log.info("received \(message.name)")
        }
        switch message {
        case .start(let id):
            startFromWatch(id)
        case .setChanged(let setID, let state):
            write { session in
                for exercise in session.workout.exercises.indices {
                    guard let set = session.workout.exercises[exercise].sets.firstIndex(where: { $0.id == setID }) else { continue }
                    let loggedAt = session.workout.exercises[exercise].sets[set].loggedAt
                    session.workout.exercises[exercise].sets[set].loggedAt = state == .open ? nil : (loggedAt ?? .now)
                    session.workout.exercises[exercise].sets[set].failed = state == .failed
                }
            }
        case .effort(let exerciseID, let effort):
            write { session in
                guard let exercise = session.workout.exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
                session.workout.exercises[exercise].effort = effort.flatMap(Effort.init(rawValue:))
            }
        case .stats(let heartRate, let activeEnergy, let distance, let speed, let zoneBounds):
            self.heartRate = heartRate
            self.activeEnergy = activeEnergy
            self.distance = distance
            self.speed = speed
            if let zoneBounds { heartRateZoneBounds = zoneBounds }
        case .finish(let endedAt):
            guard let id = sessionID else { return }
            awaitingSave = id
            endLink()
            update(id) { session in
                session.endedAt = endedAt
            }
        case .saved(let healthKitWorkoutID):
            guard let id = awaitingSave else { return }
            awaitingSave = nil
            update(id) { session in
                session.healthKitWorkoutID = healthKitWorkoutID
            }
        case .cancel:
            guard let id = sessionID else { return }
            endLink()
            update(id, resetToPlanned)
        case .sendWorkout:
            // The Watch never got the workout: send all of it again.
            guard let sessionID, let current = sessionStore.session(id: sessionID) else {
                log.error("sendWorkout: no live workout here")
                return
            }
            lastSent = nil
            sendChanges(in: current)
        case .snapshot, .whichWorkout:
            break
        }
    }

    /// The Watch started a planned session: start it here too, so both work
    /// on the same copy with the same ids, and send that copy back.
    private func startFromWatch(_ id: UUID) {
        // Already taken over: the Watch's `start` and its answer to
        // `whichWorkout` can both arrive.
        guard sessionID != id else { return }
        guard sessionID == nil else {
            log.error("start \(id) ignored: already live for \(self.sessionID?.uuidString ?? "-")")
            return
        }
        guard let planned = sessionStore.session(id: id), planned.endedAt == nil else {
            log.error("start \(id) ignored: no such session, or it's finished")
            return
        }
        if planned.startedAt == nil {
            _ = sessionStore.start(id: id)
        }
        sessionID = id
        lastSent = nil
        follow(id)
        if let current = sessionStore.session(id: id) {
            sendChanges(in: current)
        }
    }

    /// Writes a change from the Watch into the live session. The Watch has
    /// it already, so it's marked as sent before the store passes it back.
    private func write(_ change: (inout WorkoutSession) -> Void) {
        guard let sessionID, var session = sessionStore.session(id: sessionID) else { return }
        change(&session)
        lastSent = snapshot(of: session)
        sessionStore.update(session)
    }

    private func update(_ id: UUID, _ change: (inout WorkoutSession) -> Void) {
        guard var session = sessionStore.session(id: id) else { return }
        change(&session)
        sessionStore.update(session)
    }

    /// Back to planned, nothing logged: the workout was ended early.
    private func resetToPlanned(_ session: inout WorkoutSession) {
        for exercise in session.workout.exercises.indices {
            for set in session.workout.exercises[exercise].sets.indices {
                session.workout.exercises[exercise].sets[set].loggedAt = nil
                session.workout.exercises[exercise].sets[set].failed = false
            }
            session.workout.exercises[exercise].amrap?.resetRun()
            session.workout.exercises[exercise].effort = nil
        }
        session.startedAt = nil
    }

    // MARK: - Ending

    /// The session was finished here. The Watch is told and saves its
    /// recording, then sends its id; this phone's own recording is saved
    /// here.
    private func finishRecording(sessionID id: UUID, at endedAt: Date) {
        if isMirrored {
            send(.finish(endedAt: endedAt))
            awaitingSave = id
        } else if let session, builder != nil {
            pendingSave = (id, endedAt)
            session.stopActivity(with: endedAt)
        }
        endLink()
    }

    /// Stops following and forgets the live workout. A recording made here
    /// is left to finish saving, or thrown away with `discardingRecording`.
    /// A mirrored session ends on the Watch; its end reaches `handle`.
    private func endLink(discardingRecording: Bool = false) {
        following?.cancel()
        following = nil
        if waitingForWatch != nil, session == nil {
            dropsNextMirror = true
        }
        waitingForWatch?.cancel()
        waitingForWatch = nil
        sessionID = nil
        lastSent = nil
        heartRate = nil
        activeEnergy = nil
        distance = nil
        speed = nil
        heartRateZoneBounds = nil
        guard discardingRecording, let builder else { return }
        builder.discardWorkout()
        session?.end()
        session = nil
        self.builder = nil
    }

    /// This phone's own recording stopped: save it and keep its id on the
    /// session. A mirrored session that ended lets go of the link.
    private func handle(_ state: HKWorkoutSessionState, at date: Date) async {
        switch state {
        case .stopped:
            guard let builder, let session, let save = pendingSave else { return }
            pendingSave = nil
            try? await builder.endCollection(at: date)
            if let workout = try? await builder.finishWorkout() {
                update(save.sessionID) { $0.healthKitWorkoutID = workout.uuid }
            }
            session.end()
        case .ended:
            log.info("session ended")
            session = nil
            builder = nil
        default:
            break
        }
    }

    private var isMirrored: Bool {
        session != nil && builder == nil
    }

    /// Sends on the mirrored session open now: one dropped before the
    /// message's turn still gets it (a cancel or finish must reach the
    /// Watch), instead of whatever session comes next.
    private func send(_ message: LiveWorkoutMessage) {
        guard isMirrored, let session, let data = message.data else { return }
        let previous = lastSend
        lastSend = Task { [log] in
            await previous?.value
            guard session.state != .ended else { return }
            do {
                try await session.sendToRemoteWorkoutSession(data: data)
                log.info("sent \(message.name)")
            } catch {
                log.error("sending \(message.name) failed: \(error.localizedDescription)")
            }
        }
    }
}

// HealthKit calls these on a background queue.
extension LiveWorkoutManager: HKWorkoutSessionDelegate {
    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didChangeTo toState: HKWorkoutSessionState, from fromState: HKWorkoutSessionState, date: Date) {
        stateChanges.continuation.yield((toState, date))
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didFailWithError error: any Error) {
        Logger(subsystem: "FitTap", category: "LiveWorkout").error("session failed: \(error.localizedDescription)")
    }

    /// The Watch went out of range. It keeps recording and sends its result
    /// the old way at the end (`WatchSyncManager`).
    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didDisconnectFromRemoteDeviceWithError error: (any Error)?) {
        Logger(subsystem: "FitTap", category: "LiveWorkout").info("the Watch disconnected: \(error?.localizedDescription ?? "no error")")
    }

    nonisolated func workoutSession(_ workoutSession: HKWorkoutSession, didReceiveDataFromRemoteWorkoutSession data: [Data]) {
        for message in data.compactMap(LiveWorkoutMessage.init(data:)) {
            inbox.continuation.yield(message)
        }
    }
}

extension LiveWorkoutManager: HKLiveWorkoutBuilderDelegate {
    /// This phone's own recording collected new readings.
    nonisolated func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder, didCollectDataOf collectedTypes: Set<HKSampleType>) {
        let beats = HKUnit.count().unitDivided(by: .minute())
        let heartRate = collectedTypes.contains(HKQuantityType(.heartRate))
            ? workoutBuilder.statistics(for: HKQuantityType(.heartRate))?.mostRecentQuantity()?.doubleValue(for: beats)
            : nil
        let activeEnergy = collectedTypes.contains(HKQuantityType(.activeEnergyBurned))
            ? workoutBuilder.statistics(for: HKQuantityType(.activeEnergyBurned))?.sumQuantity()?.doubleValue(for: .kilocalorie())
            : nil
        Task { @MainActor in
            if let heartRate { self.heartRate = heartRate }
            if let activeEnergy { self.activeEnergy = activeEnergy }
        }
    }

    nonisolated func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {}
}
