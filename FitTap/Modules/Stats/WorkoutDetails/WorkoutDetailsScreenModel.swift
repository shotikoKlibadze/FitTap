import DesignSystem
import FactoryKit
import Foundation
import SwiftUI

/// One finished workout, as History opens it: its name, colour and times
/// from the session, and the heart rate and calories Health recorded for it
/// (read once the screen shows, through the session's Health workout id).
/// Effort comes from how its exercises were rated. A run shows the time
/// it spent in each heart-rate zone, saved when it finished. Each new best set in it
/// gets a card, whose note the on-device coach writes while the screen is
/// open (`CoachAI`, nothing saved).
@MainActor
@Observable
final class WorkoutDetailsScreenModel {
    private(set) var name = ""
    private(set) var color: Color = .clear
    private(set) var dateLine = ""
    private(set) var hero = WorkoutHeroItem(minutes: 0, averageHeartRate: nil, peakHeartRate: nil, activeEnergy: nil, effortScore: nil, source: nil)

    /// The run's time in each heart-rate zone; empty when none was saved.
    private(set) var zoneRows: [HeartRateZoneRow] = []

    /// One per exercise that beat its best, in the workout's order.
    private(set) var newBests: [NewBestItem] = []

    private let sessionID: UUID
    private var healthKitWorkoutID: UUID?
    /// What the coach is told about each new best, by exercise.
    private var facts: [UUID: NewBestFacts] = [:]

    @ObservationIgnored @Injected(\.workoutSessionStore) private var sessionStore
    @ObservationIgnored @Injected(\.healthKitManager) private var healthKit
    @ObservationIgnored @Injected(\.statsStore) private var statsStore
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore
    @ObservationIgnored @Injected(\.coachAI) private var coachAI

    init(sessionID: UUID) {
        self.sessionID = sessionID
        guard let session = sessionStore.session(id: sessionID) else { return }
        name = session.workout.name
        color = session.workout.color.color
        healthKitWorkoutID = session.healthKitWorkoutID
        let start = session.startedAt ?? session.scheduledFor
        let end = session.endedAt ?? start
        let day = start.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        dateLine = "\(day) · \(start.formatted(date: .omitted, time: .shortened)) – \(end.formatted(date: .omitted, time: .shortened))"
        hero = WorkoutHeroItem(
            minutes: Int((end.timeIntervalSince(start) / 60).rounded()),
            averageHeartRate: nil,
            peakHeartRate: nil,
            activeEnergy: nil,
            effortScore: WorkoutHeroItem.effortScore(of: session.workout.exercises.compactMap(\.effort)),
            source: nil,
        )
        zoneRows = Self.zoneRows(of: session.workout)
        let order = session.workout.exercises.sorted { $0.order < $1.order }.map(\.exerciseID)
        let bests = statsStore.newBests(inSession: sessionID)
            .sorted { (order.firstIndex(of: $0.exerciseID) ?? .max) < (order.firstIndex(of: $1.exerciseID) ?? .max) }
        for best in bests {
            let facts = NewBestFacts(best: best, exercise: exerciseStore.exercise(id: best.exerciseID))
            self.facts[best.exerciseID] = facts
            newBests.append(NewBestItem(
                id: best.exerciseID,
                exerciseName: facts.exerciseName,
                previous: facts.previousSet,
                now: facts.newSet,
                note: "",
            ))
        }
    }

    /// The first exercise with saved zone times, as rows with their ranges.
    private static func zoneRows(of workout: WorkoutTemplate) -> [HeartRateZoneRow] {
        guard let cardio = workout.exercises.sorted(by: { $0.order < $1.order }).compactMap(\.cardio).first(where: { $0.zoneSeconds != nil }),
              let seconds = cardio.zoneSeconds,
              let zones = cardio.zoneLowerBounds.flatMap(HeartRateZones.init(lowerBounds:)),
              seconds.count == zones.count
        else { return [] }
        return seconds.enumerated().map { index, time in
            HeartRateZoneRow(zone: index + 1, range: zones.rangeText(ofZone: index + 1), time: time)
        }
    }

    /// Has the coach write each new best's note, one after another, each
    /// growing on its card as it's written. Stops when the screen goes away.
    func writeNotes() async {
        for item in newBests where item.note.isEmpty {
            guard let facts = facts[item.id] else { continue }
            for await note in coachAI.newBestNote(for: facts) {
                guard let index = newBests.firstIndex(where: { $0.id == item.id }) else { break }
                newBests[index].note = note
            }
            if Task.isCancelled { return }
        }
    }

    /// Reads what Health recorded and fills in the card. Without a Health
    /// workout, or with nothing readable, the card keeps just the time and
    /// effort.
    func loadHealth() async {
        guard let healthKitWorkoutID, let summary = await healthKit.summary(ofWorkout: healthKitWorkoutID) else { return }
        hero = WorkoutHeroItem(
            minutes: Int((summary.duration / 60).rounded()),
            averageHeartRate: summary.averageHeartRate.map { Int($0.rounded()) },
            peakHeartRate: summary.peakHeartRate.map { Int($0.rounded()) },
            activeEnergy: summary.activeEnergy.map { Int($0.rounded()) },
            effortScore: hero.effortScore,
            source: summary.averageHeartRate == nil && summary.activeEnergy == nil
                ? nil
                : (summary.isFromWatch ? "From your Watch" : "From your iPhone"),
        )
    }
}
