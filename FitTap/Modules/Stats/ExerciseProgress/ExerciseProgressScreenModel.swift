import DesignSystem
import FactoryKit
import Foundation

/// One exercise's progression, opened from the Stats tab: whether the coach
/// has something to say about it, the personal best, the sessions as a
/// chart with a card under it to change the exercise's reps and weight,
/// and every session the exercise was logged in, newest first.
///
/// The reps and weight card works as the coach brief's Custom card does:
/// it starts on what the user does now (the latest session's weight and
/// reps, or the workouts' plan when that session had no single weight),
/// its two numbers open the picker workout creation uses, and Adopt plans
/// every set of the exercise at them in every workout that has it, and on
/// planned days that keep their own copy
/// (`WorkoutStore.plan(exercise:weight:reps:)`). How many sets there are
/// stays the same, and logged workouts stay as they were. Only weighted
/// lifts get the card: a workout's plan is a weight and reps.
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

    /// What the user does now: weight and reps. Nil before the exercise
    /// is logged, and for anything but a weighted lift.
    private var currentPlan: (weight: Double, reps: Int)?
    /// The numbers on the card, which Adopt plans.
    private var draftPlan: (weight: Double, reps: Int)?
    /// The reps or weight picker, open over the screen.
    var planPicker: SetValuePickerContext?
    /// True for the moment after Adopt is tapped, while the button shows
    /// its spinner.
    private(set) var isAdopting = false
    /// What the last Adopt changed; cleared once a number is picked again.
    private(set) var adoptedNote: String?

    @ObservationIgnored @Injected(\.statsStore) private var statsStore
    @ObservationIgnored @Injected(\.workoutStore) private var workoutStore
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
        currentPlan = exercise?.kind == .weightlifting ? currentWeightAndReps(latest: logs.first) : nil
        if draftPlan == nil || isCurrentDraft {
            draftPlan = currentPlan
        }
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

    // MARK: - Reps and weight

    /// The reps and weight card, or nil when it doesn't show.
    var planCard: PlanCardItem? {
        guard let draftPlan else { return nil }
        let changed = !isCurrentDraft
        return PlanCardItem(
            current: currentPlan.map { "\($0.reps) × \(load($0.weight))" } ?? "",
            reps: draftPlan.reps == 1 ? "1 rep" : "\(draftPlan.reps) reps",
            weight: load(draftPlan.weight),
            adoptTitle: isAdopting || changed ? "Adopt \(draftPlan.reps) × \(load(draftPlan.weight))" : "Pick new reps or weight",
            canAdopt: isAdopting || changed,
            isAdopting: isAdopting,
            caption: adoptedNote ?? (changed
                ? "Changes \(title) in every workout that has it. Logged workouts stay as they were."
                : "That's what you do now."),
        )
    }

    private var isCurrentDraft: Bool {
        guard let draftPlan, let currentPlan else { return draftPlan == nil && currentPlan == nil }
        return draftPlan.weight == currentPlan.weight && draftPlan.reps == currentPlan.reps
    }

    /// The latest session's weight and reps. When that session had no
    /// single weight, the workouts' stored plan stands in, as long as every
    /// workout that plans the exercise agrees.
    private func currentWeightAndReps(latest: ExerciseSessionLog?) -> (weight: Double, reps: Int)? {
        guard let latest else { return nil }
        if let weight = latest.straightWeight {
            return (weight, latest.targetReps)
        }
        let planned = workoutStore.plans(ofExercise: exerciseID)
        guard let first = planned.first, planned.allSatisfy({ $0.weight == first.weight && $0.reps == first.reps }) else {
            return nil
        }
        return (first.weight, first.reps)
    }

    /// Opens the picker on the reps or the weight, starting on the card's
    /// number.
    func didTapPlanReps() {
        openPlanPicker(.reps)
    }

    func didTapPlanWeight() {
        openPlanPicker(.weight)
    }

    private func openPlanPicker(_ field: SetValuePickerContext.Field) {
        guard let draftPlan else { return }
        planPicker = SetValuePickerContext(
            field: field,
            workoutExerciseID: exerciseID,
            setID: nil,
            exerciseName: title,
            setNumber: nil,
            exerciseKind: exercise?.kind ?? .weightlifting,
            loadMode: exercise?.loadMode,
            currentValue: field == .reps ? Double(draftPlan.reps) : draftPlan.weight,
        )
    }

    /// Takes the picked number into the card.
    func applyPlanValue(_ edit: SetValueEdit) {
        planPicker = nil
        guard var draftPlan else { return }
        switch edit.field {
        case .reps: draftPlan.reps = max(1, Int(edit.value))
        case .weight: draftPlan.weight = edit.value
        case .duration, .distance, .holdTime: return
        }
        self.draftPlan = draftPlan
        adoptedNote = nil
    }

    /// Plans the card's weight and reps into every workout with the
    /// exercise, then waits a moment so the button can show it happened.
    func adopt() async {
        guard !isAdopting, !isCurrentDraft, let draftPlan else { return }
        isAdopting = true
        defer { isAdopting = false }
        let names = workoutStore.plan(exercise: exerciseID, weight: draftPlan.weight, reps: draftPlan.reps)
        currentPlan = draftPlan
        adoptedNote = names.isEmpty
            ? "No workout has \(title) right now, so nothing changed."
            : "\(title) is now \(draftPlan.reps) × \(load(draftPlan.weight)) in \(names.formatted(.list(type: .and)))."
        try? await Task.sleep(for: .seconds(1.2))
    }

    /// "27.5 kg /side", "12.5 kg /hand", "40 kg".
    private func load(_ weight: Double) -> String {
        LoadDisplayFormatter.displayString(for: weight, loadMode: exercise?.loadMode ?? .total, unit: .kg)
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
    /// A session with a failed set is red; every other one is green. Each
    /// bar carries the session's reps added up (none for a hold), which the
    /// card can write above it. The personal best gets no bar of its own:
    /// it is written above the chart.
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
                reps: exercise?.kind == .hold ? nil : log.sets.reduce(0) { $0 + $1.reps },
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
            sets: log.sets.map { set in
                ExerciseSessionItem.SetResult(
                    text: exercise?.kind == .hold ? HoldTimeFormatter.text(set.duration ?? 0) : "\(set.reps)",
                    failed: set.failed,
                )
            },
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
