import FactoryKit
import Foundation

/// The coach's brief on one exercise, opened from the suggestion on its
/// progress screen: what the coach suggests and, when it's time to move
/// forward, three ways to do it (`ProgressionOptions`).
///
/// Adopting an option plans every set of the exercise at its weight and
/// reps in every workout that has it, and on planned days that keep their
/// own copy (`WorkoutStore.plan(exercise:weight:reps:)`). Logged workouts
/// stay as they were.
///
/// For now Swift writes every word. The larger cloud model will later
/// write the story of the exercise above the options; the options and the
/// numbers stay Swift's.
@MainActor
@Observable
final class CoachAnalysisScreenModel {
    let exerciseID: UUID

    /// "Time to load 27.5 kg." Empty until the first load.
    private(set) var headline = ""
    /// The suggestion in a sentence or two, then the latest session.
    private(set) var paragraphs: [String] = []
    /// Empty when the suggestion doesn't move the exercise forward.
    private(set) var options: [CoachOptionItem] = []
    /// The option the Adopt button will plan; the coach's pick to begin with.
    var selected: ProgressionOptionKind?
    /// What the last Adopt did, in a sentence; nil before it, and again once
    /// another option is picked.
    private(set) var adoptedNote: String?
    /// The option the workouts are planned at now: adopted here, or found
    /// in the plan on load. Nil when none of the three is.
    private(set) var adopted: ProgressionOptionKind?

    @ObservationIgnored @Injected(\.statsStore) private var statsStore
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore
    @ObservationIgnored @Injected(\.workoutStore) private var workoutStore

    @ObservationIgnored private var plans: [ProgressionOption] = []

    init(exerciseID: UUID) {
        self.exerciseID = exerciseID
    }

    /// Changes whenever a session is saved; the screen reloads on it.
    var dataRevision: Int { statsStore.revision }

    /// Adopt is live once an option is picked and it isn't the one just
    /// adopted.
    var canAdopt: Bool {
        selected != nil && selected != adopted
    }

    /// "Adopt Load jump", or "Planned" when the picked option is the plan.
    var adoptTitle: String {
        guard canAdopt else { return adopted == nil ? "Adopt" : "Planned" }
        let title = options.first { $0.id == selected }?.title ?? ""
        return "Adopt \(title)"
    }

    /// Under the button: what adopting changes, or what it just did.
    var adoptCaption: String {
        adoptedNote ?? "Changes \(exerciseName) in every workout that has it. Logged workouts stay as they were."
    }

    private var exercise: Exercise? {
        exerciseStore.exercise(id: exerciseID)
    }

    private var exerciseName: String {
        exercise?.name ?? "this exercise"
    }

    func reload() {
        let history = statsStore.history(ofExercise: exerciseID)
        guard let suggestion = CoachEngine().suggestion(for: history) else {
            headline = "Nothing to change yet"
            paragraphs = ["Keep logging \(exerciseName). The coach speaks up once there's a clear next step."]
            options = []
            plans = []
            selected = nil
            return
        }
        plans = ProgressionOptions.options(for: history, suggestion: suggestion)
        let recommended = ProgressionOptions.recommended(for: suggestion)
        let text = SuggestionWording.text(for: suggestion)
        let lastTime = [lastSession(history.first)].compactMap { $0 }
        let topReps = history.topReps
        options = plans.map { item(for: $0, recommended: recommended, topReps: topReps) }

        // The next step may already be in the plan (adopted here before, or
        // set by hand): say so instead of offering it again.
        let plannedAhead = ProgressionOptions.plannedAhead(
            of: history,
            suggestion: suggestion,
            plans: workoutStore.plans(ofExercise: exerciseID),
        )
        if let plannedAhead {
            headline = "Your next step is planned."
            paragraphs = ["\(exerciseName) is already planned at \(load(plannedAhead.weight)) × \(plannedAhead.reps) in \(plannedAhead.workoutName). Go get it; the coach looks again once it's logged."]
                + lastTime
                + ["Want a different step? Pick it and adopt it:"]
            adopted = plans.first { $0.weight == plannedAhead.weight && $0.reps == plannedAhead.reps }?.kind
            selected = adopted ?? recommended
            adoptedNote = nil
            return
        }

        headline = headline(for: suggestion, fallback: text.title)
        paragraphs = [text.message] + lastTime
        if !plans.isEmpty {
            paragraphs.append("Pick how to get there:")
        }
        adopted = nil
        if selected == nil || !plans.contains(where: { $0.kind == selected }) {
            selected = plans.isEmpty ? nil : recommended
        }
    }

    func didSelect(_ kind: ProgressionOptionKind) {
        selected = kind
        if kind != adopted {
            adoptedNote = nil
        }
    }

    /// Plans the picked option into every workout with this exercise.
    func didTapAdopt() {
        guard canAdopt, let plan = plans.first(where: { $0.kind == selected }) else { return }
        let names = workoutStore.plan(exercise: exerciseID, weight: plan.weight, reps: plan.reps)
        adopted = plan.kind
        adoptedNote = names.isEmpty
            ? "No workout has \(exerciseName) right now, so nothing changed."
            : "\(exerciseName) is now \(target(of: plan)) in \(names.formatted(.list(type: .and)))."
    }

    // MARK: - Wording

    private func headline(for suggestion: Suggestion, fallback: String) -> String {
        switch suggestion {
        case .addWeight, .tryHeavier:
            guard let next = plans.first(where: { $0.kind == .loadJump }) else { return fallback }
            return "Time to load \(LoadDisplayFormatter.trimmed(next.weight)) kg."
        case .addReps:
            return "Time to add reps."
        case .stay, .stayUntilClean, .repeatUntilEasier, .newWeight, .settleIn:
            return fallback
        }
    }

    /// "Last time: 25 kg /side, 4 × 8, nothing missed."
    private func lastSession(_ log: ExerciseSessionLog?) -> String? {
        guard let log, let weight = log.straightWeight else { return nil }
        let missed = log.missedSetCount
        let outcome = missed == 0 ? "nothing missed" : "\(missed) missed"
        return "Last time: \(load(weight)), \(log.sets.count) × \(log.targetReps), \(outcome)."
    }

    private func item(for plan: ProgressionOption, recommended: ProgressionOptionKind, topReps: Int?) -> CoachOptionItem {
        let isRecommended = plan.kind == recommended
        let recommendedTag = isRecommended ? [CoachOptionTag(title: "Recommended", style: .recommended)] : []
        switch plan.kind {
        case .loadJump:
            return CoachOptionItem(
                id: plan.kind,
                letter: "A",
                title: "Load jump",
                target: target(of: plan),
                subtitle: "Add weight, let reps drop",
                detail: "The biggest strength step. Reps build back to \(plan.reps + ProgressionOptions.loadJumpRepDrop) over the next few weeks.",
                tags: recommendedTag + [CoachOptionTag(title: "Best for strength", style: .strength)],
            )
        case .holdReps:
            return CoachOptionItem(
                id: plan.kind,
                letter: "B",
                title: "Hold reps",
                target: target(of: plan),
                subtitle: "Add weight, keep your reps",
                detail: "The fastest progress when it works, and the most likely to end in missed sets. Only on a fresh day.",
                tags: recommendedTag + [CoachOptionTag(title: "Aggressive", style: .risky)],
            )
        case .repClimb:
            let goal = max(topReps ?? 0, plan.reps + 1)
            return CoachOptionItem(
                id: plan.kind,
                letter: "C",
                title: "Rep climb",
                target: target(of: plan),
                subtitle: "Keep weight, add reps",
                detail: "Easiest on joints and recovery. Add weight once you reach \(goal) clean reps.",
                tags: recommendedTag + [CoachOptionTag(title: "Best for muscle", style: .muscle)],
            )
        }
    }

    /// "27.5 kg /side × 6".
    private func target(of plan: ProgressionOption) -> String {
        "\(load(plan.weight)) × \(plan.reps)"
    }

    /// "27.5 kg /side", "12.5 kg /hand", "BW + 10 kg", "40 kg".
    private func load(_ weight: Double) -> String {
        if exercise?.kind == .bodyweight {
            return LoadDisplayFormatter.bodyweightDisplayString(added: weight, unit: .kg)
        }
        return LoadDisplayFormatter.displayString(for: weight, loadMode: exercise?.loadMode ?? .total, unit: .kg)
    }
}
