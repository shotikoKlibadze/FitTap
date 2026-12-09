import DesignSystem
import FactoryKit
import Foundation

/// One exercise's progression, opened from the Stats tab: whether the coach
/// has something to say about it, the personal best, and every session the
/// exercise was logged in, newest first.
@MainActor
@Observable
final class ExerciseProgressScreenModel {
    let exerciseID: UUID

    /// Whether the Coach button shows: true for any exercise,
    /// weighted, bodyweight or hold, once it has enough logged sessions
    /// for an analysis to say something (`CoachEngine.minimumSessions`).
    /// It doesn't wait for the rules: they only cover weighted lifts, and
    /// the analysis is written by the cloud model from the sessions.
    private(set) var showsCoachAnalysis = false
    /// Whether the AI can write the brief right now. When it can't, the
    /// Coach button shows the crossed-out Apple Intelligence mark; it
    /// still opens the brief, which then uses its Swift-written text.
    private(set) var isCoachAvailable = true
    private(set) var personalBest: PersonalBestItem?
    /// The newest sessions as chart bars, oldest first.
    private(set) var chartBars: [SessionBar] = []
    private(set) var sessions: [ExerciseSessionItem] = []
    var destination: ExerciseProgressScreenDestination?

    @ObservationIgnored @Injected(\.statsStore) private var statsStore
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore
    @ObservationIgnored @Injected(\.coachAI) private var coachAI

    init(exerciseID: UUID) {
        self.exerciseID = exerciseID
    }

    var title: String {
        exercise?.name ?? "Exercise"
    }

    /// Changes whenever a session is saved; the screen reloads on it.
    var dataRevision: Int { statsStore.revision }

    private var exercise: Exercise? {
        exerciseStore.exercise(id: exerciseID)
    }

    /// Reads the exercise's history again.
    func reload() {
        let logs = statsStore.history(ofExercise: exerciseID)
        sessions = logs.compactMap(sessionItem)
        let best = logs
            .compactMap { log in log.bestSet.map { (set: $0, date: log.date) } }
            .max { $0.set.rank < $1.set.rank }
        personalBest = best.map { bestItem($0.set, date: $0.date) }
        chartBars = bars(for: logs)
        showsCoachAnalysis = logs.count >= CoachEngine.minimumSessions
        isCoachAvailable = coachAI.writesBrief
    }

    /// The Coach button opens the coach's brief, written by the standard
    /// cloud model (`CoachCloudModelChoice.standard`).
    ///
    /// The debug model picker is still in the project and still reachable
    /// as a destination (`.coachModelPicker`); it just isn't on the way
    /// any more. Point this at it again to compare models.
    func didTapCoachAnalysis() {
        destination = .coachAnalysis(exerciseID: exerciseID)
    }

    // MARK: - Mapping

    /// Turns the newest sessions into chart bars, oldest first.
    ///
    /// A bar's height is the session's top set, measured the way this
    /// exercise is: seconds for a hold, kilos for a lift. A bodyweight
    /// exercise is measured in added kilos if any session on the chart
    /// added weight, and in reps otherwise, so pull-ups done without
    /// weight aren't a row of zero-height bars.
    ///
    /// A session with a failed set is red; every other one is green. The
    /// personal best gets no bar of its own: it is written above the chart.
    private func bars(for logs: [ExerciseSessionLog]) -> [SessionBar] {
        let recent = logs.prefix(SessionBarChart.maximumBars).reversed()
        let usesWeight = recent.contains { ($0.topSet?.weight ?? 0) > 0 }
        return recent.compactMap { log in
            guard let top = log.topSet else { return nil }
            let value: Double = switch exercise?.kind {
            case .hold: top.duration ?? 0
            case .bodyweight: usesWeight ? top.weight ?? 0 : Double(top.reps)
            case .weightlifting, .cardio, nil: top.weight ?? 0
            }
            return SessionBar(
                id: log.sessionID,
                value: value,
                label: log.date.formatted(.dateTime.month(.abbreviated).day()),
                kind: log.hasFailedSet ? .failed : .clean,
            )
        }
    }

    private func sessionItem(_ log: ExerciseSessionLog) -> ExerciseSessionItem? {
        guard let top = log.topSet else { return nil }
        let load = loadText(top)
        return ExerciseSessionItem(
            id: log.sessionID,
            title: log.date.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day()),
            value: load.value,
            valueSuffix: load.suffix,
            sets: exercise?.kind == .hold ? "\(log.sets.count) sets" : "\(log.sets.count)×\(top.reps)",
            failed: log.hasFailedSet,
            effort: log.effort,
        )
    }

    /// "20 kg" + "/side", "BW", "BW + 5 kg", or a hold's "1 min".
    private func loadText(_ set: SetEntry) -> (value: String, suffix: String?) {
        switch exercise?.kind {
        case .hold:
            return (HoldTimeFormatter.text(set.duration ?? 0), nil)
        case .bodyweight:
            return (LoadDisplayFormatter.bodyweightDisplayString(added: set.weight, unit: .kg), nil)
        case .weightlifting, .cardio, nil:
            let loadMode = exercise?.loadMode ?? .total
            let value = LoadDisplayFormatter.displayString(for: set.weight, loadMode: .total, unit: .kg)
            let suffix: String? = switch loadMode {
            case .perSide: "/side"
            case .perHand: "/hand"
            case .machineStack, .total: nil
            }
            return (value, set.weight == nil ? nil : suffix)
        }
    }

    /// "21.25" "kg × 8" per side, "BW + 5" "kg × 6", "BW" "× 12", or
    /// "1:30" "min".
    private func bestItem(_ set: SetEntry, date: Date) -> PersonalBestItem {
        let day = date.formatted(.dateTime.month(.abbreviated).day())
        switch exercise?.kind {
        case .hold:
            let parts = HoldTimeFormatter.parts(set.duration ?? 0)
            return PersonalBestItem(number: parts.value, detail: parts.unit, qualifier: nil, date: day)
        case .bodyweight:
            guard let added = set.weight, added > 0 else {
                return PersonalBestItem(number: "BW", detail: "× \(set.reps)", qualifier: nil, date: day)
            }
            return PersonalBestItem(number: "BW + \(LoadDisplayFormatter.trimmed(added))", detail: "kg × \(set.reps)", qualifier: nil, date: day)
        case .weightlifting, .cardio, nil:
            let weight = set.weight.map(LoadDisplayFormatter.trimmed) ?? "—"
            let qualifier: String? = switch exercise?.loadMode {
            case .perSide: "per side"
            case .perHand: "per hand"
            case .machineStack, .total, nil: nil
            }
            return PersonalBestItem(number: weight, detail: "kg × \(set.reps)", qualifier: qualifier, date: day)
        }
    }
}
