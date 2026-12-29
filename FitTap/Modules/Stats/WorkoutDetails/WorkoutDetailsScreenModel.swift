import DesignSystem
import FactoryKit
import Foundation
import SwiftUI

/// One finished workout, as History and Home open it: its name, colour and
/// times from the session. A strength workout gets tiles of its duration,
/// sets, volume and new bests, and its exercises, each with how it felt and
/// its sets. A cardio workout gets the run: distance, time, heart rate,
/// calories and effort, its speeds, and the time and average speed in each
/// heart-rate zone, all as saved when it finished. Each new best is listed
/// with what got better: more weight, more reps or a longer hold.
@MainActor
@Observable
final class WorkoutDetailsScreenModel {
    private(set) var name = ""
    private(set) var color: Color = .clear
    private(set) var dateLine = ""
    /// Two to a row at the top.
    private(set) var tiles: [WorkoutStatTile] = []
    /// The exercises in the workout's order.
    private(set) var exercises: [WorkoutExerciseLogItem] = []

    /// A cardio workout's numbers; nil for strength.
    private(set) var run: RunDetailsItem?

    /// One per exercise that beat its best, in the workout's order.
    private(set) var newBests: [NewBestItem] = []

    private let sessionID: UUID

    @ObservationIgnored @Injected(\.workoutSessionStore) private var sessionStore
    @ObservationIgnored @Injected(\.statsStore) private var statsStore
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore

    init(sessionID: UUID) {
        self.sessionID = sessionID
        guard let session = sessionStore.session(id: sessionID) else { return }
        name = session.workout.name
        color = session.workout.color.color
        let start = session.startedAt ?? session.scheduledFor
        let end = session.endedAt ?? start
        let day = start.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
        dateLine = "\(day) · \(start.formatted(date: .omitted, time: .shortened)) – \(end.formatted(date: .omitted, time: .shortened))"
        let ordered = session.workout.exercises.sorted { $0.order < $1.order }
        let order = ordered.map(\.exerciseID)
        let bests = statsStore.newBests(inSession: sessionID)
            .sorted { (order.firstIndex(of: $0.exerciseID) ?? .max) < (order.firstIndex(of: $1.exerciseID) ?? .max) }
        newBests = bests.map { newBestItem($0) }
        let bestIDs = Set(bests.map(\.exerciseID))
        exercises = ordered.map { workoutExercise in
            logItem(workoutExercise, isNewBest: bestIDs.contains(workoutExercise.exerciseID))
        }
        tiles = Self.tiles(
            of: session.workout,
            ordered: ordered,
            minutes: Int((end.timeIntervalSince(start) / 60).rounded()),
            bestNames: newBests.map(\.exerciseName),
        )
        guard session.workout.type == .cardio,
              let runExercise = ordered.first(where: { $0.cardio != nil }),
              let cardio = runExercise.cardio
        else { return }
        run = Self.runItem(cardio, effort: runExercise.effort)
        // Measured by the Watch: it saved the workout to Health, or sent
        // the zones and readings.
        if session.healthKitWorkoutID != nil || cardio.zoneSeconds != nil || cardio.timeline != nil {
            dateLine += " · Apple Watch"
        }
    }

    // MARK: - Run

    /// The run layout's numbers from what the run saved.
    private static func runItem(_ cardio: CardioEntry, effort: Effort?) -> RunDetailsItem {
        let km = (cardio.distanceMeters ?? 0) / 1000
        let heartRates = cardio.timeline?.compactMap(\.heartRate) ?? []
        return RunDetailsItem(
            headline: km > 0
                ? km.formatted(.number.precision(.fractionLength(2)))
                : "\(Int((cardio.duration / 60).rounded()))",
            headlineUnit: km > 0 ? "km" : "min",
            time: clock(cardio.duration),
            averageHeartRate: cardio.averageHeartRate.map { "\(Int($0.rounded()))" },
            maxHeartRate: heartRates.max().map { "\(Int($0.rounded()))" },
            activeEnergy: cardio.activeEnergy.map { "\(Int($0.rounded()))" },
            effort: effort,
            speeds: speeds(cardio, km: km),
            zones: zones(cardio),
        )
    }

    /// Average, top (the fastest reading) and pace; none without a distance.
    private static func speeds(_ cardio: CardioEntry, km: Double) -> [RunDetailsItem.Speed] {
        guard km > 0, cardio.duration > 0 else { return [] }
        let hours = cardio.duration / 3600
        var speeds = [RunDetailsItem.Speed(id: "average", title: "Avg speed", value: kmh(km / hours), unit: "km/h", isHighlighted: true)]
        if let top = cardio.timeline?.compactMap(\.speed).max(), top > 0 {
            speeds.append(RunDetailsItem.Speed(id: "top", title: "Top speed", value: kmh(top * 3.6), unit: "km/h"))
        }
        let secondsPerKm = Int((cardio.duration / km).rounded())
        speeds.append(RunDetailsItem.Speed(
            id: "pace",
            title: "Pace",
            value: "\(secondsPerKm / 60)'\(String(format: "%02d", secondsPerKm % 60))\"",
            unit: "/km",
        ))
        return speeds
    }

    /// Every zone with its range, time and average speed, from the saved
    /// zone times and the ranges they were counted against.
    private static func zones(_ cardio: CardioEntry) -> [RunDetailsItem.Zone] {
        guard let seconds = cardio.zoneSeconds,
              let zones = cardio.zoneLowerBounds.flatMap(HeartRateZones.init(lowerBounds:)),
              seconds.count == zones.count
        else { return [] }
        return seconds.enumerated().map { index, time in
            let number = index + 1
            return RunDetailsItem.Zone(
                number: number,
                range: zones.rangeText(ofZone: number),
                speed: cardio.averageSpeed(inZone: number).map { kmh($0 * 3.6) } ?? "—",
                time: clock(time),
                seconds: time,
            )
        }
    }

    /// "7.6".
    private static func kmh(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(1)))
    }

    /// "59:15", or "1:02:15" from an hour up.
    private static func clock(_ seconds: TimeInterval) -> String {
        let duration = Duration.seconds(seconds.rounded())
        return seconds >= 3600
            ? duration.formatted(.time(pattern: .hourMinuteSecond))
            : duration.formatted(.time(pattern: .minuteSecond(padMinuteToLength: 2)))
    }

    /// Duration, then a strength workout's sets, volume and new bests, or a
    /// cardio workout's distance when one was logged.
    private static func tiles(of workout: WorkoutTemplate, ordered: [WorkoutExercise], minutes: Int, bestNames: [String]) -> [WorkoutStatTile] {
        var tiles = [WorkoutStatTile(id: "duration", title: "Duration", value: "\(minutes)", unit: "min", tint: .workout)]
        if workout.type == .cardio {
            let meters = ordered.compactMap(\.cardio?.distanceMeters).reduce(0, +)
            if meters > 0 {
                let km = (meters / 1000).formatted(.number.precision(.fractionLength(0...2)))
                tiles.append(WorkoutStatTile(id: "distance", title: "Distance", value: km, unit: "km"))
            }
            return tiles
        }
        let logged = ordered.flatMap(\.sets).filter { $0.loggedAt != nil }
        let volume = logged.reduce(0.0) { $0 + ($1.weight ?? 0) * Double($1.reps) }
        let exercises = ordered.count == 1 ? "in 1 exercise" : "in \(ordered.count) exercises"
        let bestsUnit = switch bestNames.count {
        case 0: "none this time"
        case 1: bestNames[0]
        default: "exercises"
        }
        tiles += [
            WorkoutStatTile(id: "sets", title: "Sets", value: "\(logged.count)", unit: exercises),
            WorkoutStatTile(id: "volume", title: "Volume", value: Int(volume.rounded()).formatted(), unit: "kg"),
            WorkoutStatTile(
                id: "bests",
                title: bestNames.count > 1 ? "New bests" : "New best",
                value: "\(bestNames.count)",
                unit: bestsUnit,
                tint: bestNames.isEmpty ? .none : .best,
            ),
        ]
        return tiles
    }

    // MARK: - Mapping

    /// The new best set as entered, and only what got better than the best
    /// it beat.
    private func newBestItem(_ best: NewBest) -> NewBestItem {
        let facts = NewBestFacts(best: best, exercise: exerciseStore.exercise(id: best.exerciseID))
        let improvement = switch best.kind {
        case .heavier:
            "Weight up \(LoadDisplayFormatter.trimmed((best.set.weight ?? 0) - (best.previous.weight ?? 0))) kg"
        case .moreReps:
            "Reps up \(best.set.reps - best.previous.reps)"
        case .longerHold:
            "Hold up \(HoldTimeFormatter.text((best.set.duration ?? 0) - (best.previous.duration ?? 0)))"
        }
        return NewBestItem(id: best.exerciseID, exerciseName: facts.exerciseName, now: facts.newSet, improvement: improvement)
    }

    /// One exercise on the list, its sets in their order. A cardio effort
    /// is a single entry of its time and distance.
    private func logItem(_ workoutExercise: WorkoutExercise, isNewBest: Bool) -> WorkoutExerciseLogItem {
        let exercise = exerciseStore.exercise(id: workoutExercise.exerciseID)
        let chips: [WorkoutSetChip]
        if let amrap = workoutExercise.amrap {
            // "8 rounds · 20 min" once logged; just the time when it wasn't done.
            let text = amrap.rounds.map { "\($0 == 1 ? "1 round" : "\($0) rounds") · \(amrap.minutes) min" }
            chips = [WorkoutSetChip(
                id: workoutExercise.id,
                text: text ?? "\(amrap.minutes) min",
                style: amrap.rounds == nil ? .notDone : .done,
            )]
        } else if let cardio = workoutExercise.cardio {
            chips = [WorkoutSetChip(id: workoutExercise.id, text: Self.cardioText(cardio), style: .done)]
        } else {
            chips = workoutExercise.sets.sorted { $0.order < $1.order }.map { set in
                let style: WorkoutSetChip.Style = set.loggedAt == nil ? .notDone : (set.failed ? .failed : .done)
                return WorkoutSetChip(id: set.id, text: Self.setText(set, kind: exercise?.kind), style: style)
            }
        }
        return WorkoutExerciseLogItem(
            id: workoutExercise.id,
            name: workoutExercise.amrap == nil ? (exercise?.name ?? "Exercise") : "AMRAP",
            isNewBest: isNewBest,
            effort: workoutExercise.effort,
            isNotDone: workoutExercise.amrap.map { $0.rounds == nil }
                ?? (workoutExercise.cardio == nil && !workoutExercise.sets.isEmpty && workoutExercise.sets.allSatisfy { $0.loggedAt == nil }),
            chips: chips,
        )
    }

    /// "10×20" reps × weight, "12×+10" with weight added to bodyweight,
    /// "12 reps" with none, or a hold's "45 s".
    private static func setText(_ set: SetEntry, kind: ExerciseKind?) -> String {
        if kind == .hold, let duration = set.duration {
            return HoldTimeFormatter.text(duration)
        }
        guard let weight = set.weight, weight > 0 else { return "\(set.reps) reps" }
        let load = LoadDisplayFormatter.trimmed(weight)
        return kind == .bodyweight ? "\(set.reps)×+\(load)" : "\(set.reps)×\(load)"
    }

    /// "30 min · 5.2 km", or just the time without a distance.
    private static func cardioText(_ cardio: CardioEntry) -> String {
        let minutes = "\(Int((cardio.duration / 60).rounded())) min"
        guard let meters = cardio.distanceMeters, meters > 0 else { return minutes }
        return "\(minutes) · \((meters / 1000).formatted(.number.precision(.fractionLength(0...1)))) km"
    }
}
