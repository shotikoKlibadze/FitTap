import DesignSystem
import FactoryKit
import Foundation

/// A cardio workout being done: a run watched on the phone, which stands
/// on the treadmill. Nothing is tapped during it. The Watch measures
/// (heart rate, calories, distance, speed) and this model turns the
/// readings into what the screen shows: the heart-rate zone, how far along
/// the gauge the knob sits, how long the zone has been held, how long the
/// run has spent in each zone, and the numbers as text.
///
/// Finishing writes what was measured, time in each zone included, into
/// the session's first cardio exercise and stamps the end. Ending early throws the session away, like
/// a strength workout: one started just now is removed, a planned one goes
/// back to planned.
///
/// The readings come from `LiveWorkoutManager`, which this model follows
/// and copies, rather than reading it directly: the manager forgets its
/// readings the moment a workout ends, and the Watch can end it (its
/// Finish), after which the last distance is still needed to save the run.
@MainActor
@Observable
final class CardioWorkoutSessionScreenModel {
    /// The ✕ has opened into "End this run?".
    var isConfirmingExit = false
    /// The Watch finished or ended the workout; the screen closes.
    private(set) var endedElsewhere: EndedElsewhere?
    private(set) var title = ""
    private(set) var color: WorkoutColor = .green
    private(set) var startedAt = Date.now
    /// Beats per minute now; nil when nothing measures it.
    private(set) var heartRate: Double?
    /// The zone the heart rate is in, counted from 1; nil without a reading.
    private(set) var zone: Int?
    /// When the heart rate entered `zone`.
    private(set) var zoneEnteredAt: Date?
    /// Seconds spent in each zone (keyed from 1) before the current stay in
    /// `zone`. Time without a heart rate counts toward none.
    private var zoneTimes: [Int: TimeInterval] = [:]

    /// Active kilocalories so far.
    private var activeEnergy: Double?
    /// Metres so far.
    private var distance: Double?
    /// Metres per second now.
    private var speed: Double?
    /// Health's zones once the recording device has sent them; estimated
    /// from age until then.
    private var zones = HeartRateZones.estimated(age: ProfileData.profile.age)

    private let sessionID: UUID
    /// Created by tapping Start, rather than planned beforehand.
    private let startedFresh: Bool
    /// Finished or ended here: the stored session's end is this screen's own.
    private var isClosing = false
    private var hasAppeared = false

    @ObservationIgnored
    @Injected(\.workoutSessionStore) private var sessionStore
    @ObservationIgnored
    @Injected(\.liveWorkoutManager) private var liveWorkout

    init(sessionID: UUID, startedFresh: Bool) {
        self.sessionID = sessionID
        self.startedFresh = startedFresh
        guard let session = sessionStore.session(id: sessionID) else { return }
        title = session.workout.name
        color = session.workout.color
        startedAt = session.startedAt ?? .now
    }

    /// Once, when the screen first shows: not in `init`, which SwiftUI
    /// reruns whenever the parent redraws. Has the Watch record the workout
    /// (or records it here), then follows its readings and the stored
    /// session.
    func didAppear() {
        guard !hasAppeared else { return }
        hasAppeared = true
        followStore()
        followReadings()
        guard let session = sessionStore.session(id: sessionID), session.startedAt != nil, session.endedAt == nil else { return }
        liveWorkout.begin(sessionID: sessionID)
    }

    // MARK: - Readings

    /// Everything the recording device measures, as of now.
    private struct Readings: Equatable, Sendable {
        var heartRate: Double?
        var activeEnergy: Double?
        var distance: Double?
        var speed: Double?
        var zoneBounds: [Double]?
    }

    /// Copies each new set of readings while this workout is the live one.
    private func followReadings() {
        let liveWorkout = liveWorkout
        let sessionID = sessionID
        Task { [weak self] in
            let changes = Observations { @MainActor in
                liveWorkout.sessionID == sessionID
                    ? Readings(
                        heartRate: liveWorkout.heartRate,
                        activeEnergy: liveWorkout.activeEnergy,
                        distance: liveWorkout.distance,
                        speed: liveWorkout.speed,
                        zoneBounds: liveWorkout.heartRateZoneBounds,
                    )
                    : nil
            }
            for await readings in changes {
                guard let self, !self.isClosing else { return }
                self.take(readings)
            }
        }
    }

    /// The live workout ending (nil) changes nothing: the last readings
    /// stay, so a run finished on the Watch can still be saved with them.
    private func take(_ readings: Readings?) {
        guard let readings else { return }
        activeEnergy = readings.activeEnergy
        distance = readings.distance
        speed = readings.speed
        if let health = readings.zoneBounds.flatMap(HeartRateZones.init(lowerBounds:)) {
            zones = health
        }
        heartRate = readings.heartRate
        let current = readings.heartRate.map(zones.zone(for:))
        guard current != zone else { return }
        let now = Date.now
        if let zone, let zoneEnteredAt {
            zoneTimes[zone, default: 0] += now.timeIntervalSince(zoneEnteredAt)
        }
        zone = current
        zoneEnteredAt = current == nil ? nil : now
    }

    // MARK: - What the screen shows

    var zoneCount: Int {
        zones.count
    }

    /// How far along the gauge the knob sits, 0…1. Without a reading the
    /// gauge shows no knob, so the 0 is never seen.
    var gaugePosition: Double {
        heartRate.map(zones.position(of:)) ?? 0
    }

    /// Every zone with its heart-rate range and the time spent in it; the
    /// zone the heart rate is in now keeps counting on screen.
    var zoneRows: [HeartRateZoneRow] {
        (1...zones.count).map { number in
            HeartRateZoneRow(
                zone: number,
                range: zones.rangeText(ofZone: number),
                time: zoneTimes[number] ?? 0,
                runningSince: number == zone ? zoneEnteredAt : nil,
            )
        }
    }

    /// "165", or "—" when nothing records calories.
    var activeEnergyText: String {
        activeEnergy.map { "\(Int($0.rounded()))" } ?? Self.noReading
    }

    /// Kilometres per hour with one decimal: "10.0".
    var speedText: String {
        speed.map { ($0 * 3.6).formatted(.number.precision(.fractionLength(1))) } ?? Self.noReading
    }

    /// Kilometres with two decimals: "2.38".
    var distanceText: String {
        distance.map { ($0 / 1000).formatted(.number.precision(.fractionLength(2))) } ?? Self.noReading
    }

    private static let noReading = "—"

    // MARK: - Following the store

    /// The Watch can finish or end the workout: either closes this screen.
    private func followStore() {
        let sessionStore = sessionStore
        let sessionID = sessionID
        Task { [weak self] in
            let changes = Observations { @MainActor in sessionStore.session(id: sessionID) }
            for await session in changes {
                guard let self, !self.isClosing else { return }
                self.storeChanged(session)
            }
        }
    }

    private func storeChanged(_ session: WorkoutSession?) {
        guard let session, session.startedAt != nil else {
            isClosing = true
            endedElsewhere = .endedEarly
            return
        }
        guard let endedAt = session.endedAt else { return }
        isClosing = true
        // Finished on the Watch: the end is stamped, the run isn't written yet.
        var finished = session
        record(in: &finished, endedAt: endedAt)
        sessionStore.update(finished)
        endedElsewhere = .finished
    }

    // MARK: - Ending

    /// Writes the run and stamps the end; the session counts as done from
    /// here on. `LiveWorkoutManager` sees the end and has the Watch save
    /// its recording.
    func finish() {
        isClosing = true
        guard var session = sessionStore.session(id: sessionID) else { return }
        let endedAt = Date.now
        record(in: &session, endedAt: endedAt)
        session.endedAt = endedAt
        sessionStore.update(session)
    }

    /// Turns the workout's first cardio exercise from a plan into what
    /// happened: the real duration and start, and, when the Watch measured
    /// them, the distance, the average speed over the whole run, and the
    /// time in each heart-rate zone (with the zones it was counted against).
    ///
    /// What wasn't measured stays as planned. Without a Watch there is no
    /// distance, and the planned speed (the treadmill setting the user
    /// chose) is still the best guess.
    ///
    /// > Important: The whole run goes to one exercise. A cardio workout
    /// > with several exercises keeps the planned values of the others.
    private func record(in session: inout WorkoutSession, endedAt: Date) {
        guard let index = session.workout.exercises.indices
            .sorted(by: { session.workout.exercises[$0].order < session.workout.exercises[$1].order })
            .first(where: { session.workout.exercises[$0].sets.isEmpty })
        else { return }
        let duration = max(endedAt.timeIntervalSince(startedAt), 0)
        var entry = session.workout.exercises[index].cardio ?? CardioEntry(duration: duration)
        entry.duration = duration
        entry.startedAt = startedAt
        if let distance, distance > 0 {
            entry.distanceMeters = distance
            if duration > 0 {
                entry.speedKmh = distance / duration * 3.6
            }
        }
        var times = zoneTimes
        if let zone, let zoneEnteredAt {
            times[zone, default: 0] += max(endedAt.timeIntervalSince(zoneEnteredAt), 0)
        }
        if times.values.contains(where: { $0 > 0 }) {
            entry.zoneSeconds = (1...zones.count).map { times[$0] ?? 0 }
            entry.zoneLowerBounds = zones.lowerBounds
        }
        session.workout.exercises[index].cardio = entry
    }

    /// Throws the session away: removed if it was started just now, back to
    /// planned and not started if it was planned.
    func discard() {
        isClosing = true
        if startedFresh {
            sessionStore.remove(id: sessionID)
            return
        }
        guard var session = sessionStore.session(id: sessionID) else { return }
        session.startedAt = nil
        sessionStore.update(session)
    }
}
