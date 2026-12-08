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
/// Swift writes every word first: that brief is what shows without a
/// cloud model, and what the screen goes back to if the model fails. When
/// a cloud model is there (`CoachAI.writesBrief`), `writeStory()` has it
/// write the brief instead: "Pick your path", its analysis, and its own
/// three choices as cards. Those cards can only be read. Swift's options
/// and their Adopt button belong to the Swift brief and don't show with
/// the model's.
///
/// Nothing on this screen uses the on-device model: an analysis needs the
/// reasoning of a large one.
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
    /// The Adopt button belongs to Swift's own options; the model's
    /// choices have no kind and can't be adopted.
    var showsAdopt: Bool { options.contains { $0.kind != nil } }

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
    @ObservationIgnored @Injected(\.coachAI) private var coachAI
    /// The facts `writeStory()` gives the cloud model for the brief
    /// `reload()` just built. Nil when this brief keeps its Swift text (too
    /// few sessions to analyse, or a next step that is already planned).
    @ObservationIgnored private var story: BriefFacts?

    @ObservationIgnored private var plans: [ProgressionOption] = []

    /// The cloud model that writes the analysis.
    private let model: CoachCloudModelChoice
    /// "Coach's brief", or the model's name when one was picked on the way
    /// in, so two briefs being compared can be told apart.
    let title: String

    init(exerciseID: UUID, model: CoachCloudModelChoice? = nil) {
        self.exerciseID = exerciseID
        self.model = model ?? .standard
        title = model?.title ?? "Coach's brief"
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
        let title = options.first { $0.kind == selected }?.title ?? ""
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
            // The rules have nothing to say: too few sessions, or a kind of
            // exercise they don't cover (bodyweight, holds, mixed weights).
            // The cloud model can still analyse the sessions.
            options = []
            plans = []
            selected = nil
            headline = "How it's going"
            let swiftParagraphs = ["Keep logging \(exerciseName). The coach speaks up once there's a clear next step."]
            show(swiftParagraphs)
            story = history.count >= CoachEngine.minimumSessions ? facts(for: history) : nil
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
            story = nil
            return
        }

        headline = headline(for: suggestion, fallback: text.title)
        let swiftParagraphs = [text.message] + lastTime
        show(swiftParagraphs)
        story = facts(for: history)
        adopted = nil
        if selected == nil || !plans.contains(where: { $0.kind == selected }) {
            selected = plans.isEmpty ? nil : recommended
        }
    }

    /// Has the cloud model write the brief `reload()` built, showing it
    /// as it grows. Returns at once when there is no cloud model or this
    /// brief keeps its Swift text, and says which in the debug console.
    ///
    /// Swift's brief is cleared first, so the reader doesn't start on one
    /// and have it replaced a second later: the headline becomes "Pick
    /// your path", then the analysis arrives, then the three cards. If the
    /// model fails, `reload()` puts Swift's brief back.
    func writeStory() async {
        guard let story else {
            debugPrint("not asking the cloud model: this brief keeps its Swift text (too few sessions, or the next step is already planned)")
            return
        }
        guard coachAI.writesBrief else {
            debugPrint("not asking the cloud model: \(coachAI.briefUnavailableNote ?? "none available")")
            return
        }
        headline = "Pick your path"
        paragraphs = []
        options = []
        selected = nil
        do {
            for try await brief in coachAI.brief(for: story, model: model) {
                paragraphs = [brief.analysis]
                options = brief.choices.enumerated().map { index, choice in item(for: choice, at: index) }
            }
        } catch {
            reload()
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

    /// Puts the text under the headline on screen, with the line that
    /// leads into the option cards after it when there are any. That line
    /// is always Swift's.
    private func show(_ text: [String]) {
        paragraphs = text + (plans.isEmpty ? [] : ["Pick how to get there:"])
    }

    /// Says in the Xcode console why the cloud model was or wasn't asked.
    /// Debug builds only.
    private func debugPrint(_ message: String) {
        #if DEBUG
        print("🟡 CoachAnalysis: \(message)")
        #endif
    }

    private func facts(for history: [ExerciseSessionLog]) -> BriefFacts {
        BriefFacts(
            exerciseName: exerciseName,
            kind: exercise?.kind ?? .weightlifting,
            loadNote: loadNote,
            history: history,
        )
    }

    /// How this exercise's weights are meant, for the model.
    private var loadNote: String? {
        if exercise?.kind == .bodyweight { return "added on top of bodyweight" }
        return switch exercise?.loadMode {
        case .perSide: "per side"
        case .perHand: "per hand"
        case .machineStack, .total, nil: nil
        }
    }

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

    /// One of the model's choices as a card. The letter comes from its
    /// place, and so does "Recommended": the model puts its pick first.
    /// The card's colour follows what the choice is tagged as.
    private func item(for choice: BriefChoice, at index: Int) -> CoachOptionItem {
        let tags = choice.tags.reduce(into: [BriefTag]()) { unique, tag in
            if !unique.contains(tag) { unique.append(tag) }
        }
        let accent: CoachOptionAccent = if tags.contains(.aggressive) {
            .risky
        } else if tags.contains(.bestForMuscle) || tags.contains(.safest) {
            .muscle
        } else {
            .strength
        }
        let recommended = index == 0 ? [CoachOptionTag(title: "Recommended", style: .recommended)] : []
        return CoachOptionItem(
            kind: nil,
            letter: ["A", "B", "C"][min(index, 2)],
            accent: accent,
            title: choice.title,
            target: choice.target,
            subtitle: nil,
            detail: choice.reason,
            tags: recommended + tags.map { tag in
                switch tag {
                case .bestForStrength: CoachOptionTag(title: "Best for strength", style: .strength)
                case .bestForMuscle: CoachOptionTag(title: "Best for muscle", style: .muscle)
                case .aggressive: CoachOptionTag(title: "Aggressive", style: .risky)
                case .safest: CoachOptionTag(title: "Safest", style: .muscle)
                }
            },
        )
    }

    private func item(for plan: ProgressionOption, recommended: ProgressionOptionKind, topReps: Int?) -> CoachOptionItem {
        let isRecommended = plan.kind == recommended
        let recommendedTag = isRecommended ? [CoachOptionTag(title: "Recommended", style: .recommended)] : []
        switch plan.kind {
        case .loadJump:
            return CoachOptionItem(
                kind: plan.kind,
                letter: "A",
                accent: .strength,
                title: "Load jump",
                target: target(of: plan),
                subtitle: "Add weight, let reps drop",
                detail: "The biggest strength step. Reps build back to \(plan.reps + ProgressionOptions.loadJumpRepDrop) over the next few weeks.",
                tags: recommendedTag + [CoachOptionTag(title: "Best for strength", style: .strength)],
            )
        case .holdReps:
            return CoachOptionItem(
                kind: plan.kind,
                letter: "B",
                accent: .risky,
                title: "Hold reps",
                target: target(of: plan),
                subtitle: "Add weight, keep your reps",
                detail: "The fastest progress when it works, and the most likely to end in missed sets. Only on a fresh day.",
                tags: recommendedTag + [CoachOptionTag(title: "Aggressive", style: .risky)],
            )
        case .repClimb:
            let goal = max(topReps ?? 0, plan.reps + 1)
            return CoachOptionItem(
                kind: plan.kind,
                letter: "C",
                accent: .muscle,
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
