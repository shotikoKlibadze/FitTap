import FactoryKit
import Foundation

/// The coach's brief on one exercise, opened from its progress screen: an
/// analysis of how it's going and three ways forward to pick from.
///
/// Adopting a card plans every set of the exercise at its weight and
/// reps in every workout that has it, and on planned days that keep their
/// own copy (`WorkoutStore.plan(exercise:weight:reps:)`). Logged workouts
/// stay as they were.
///
/// The button under the cards follows the picked card. If the card is
/// what the user did last time, there is nothing to adopt: the button
/// reads "Leave as is" and goes back. If the card is a change, the button
/// reads "Adopt …" and a separate "Leave as is" appears under it as the
/// way out.
///
/// Swift writes a brief first, with its own options: that is what shows
/// without a cloud model, and what the screen goes back to if the model
/// fails. When a cloud model is there (`CoachAI.writesBrief`),
/// `writeStory()` has it write the brief instead: "Pick your path", its
/// analysis, and its own three choices as cards.
///
/// > Important: The model's choices carry weights and reps it chose
/// > itself, and adopting one writes them into the user's workouts
/// > unchecked. That is accepted while models are being compared in debug
/// > builds. Only weighted lifts can be adopted so far: the plan a
/// > workout stores is a weight and reps, which doesn't fit a hold, and
/// > hasn't been tried for bodyweight exercises.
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
    /// True from the moment the screen opens until there is something to
    /// read: the screen shows only its loading dots, with no title and no
    /// back button. It starts true so the Swift brief never flashes up
    /// before the cloud model's; `reload()` and `writeStory()` turn it off.
    private(set) var isLoading = true
    /// True while the cloud model's brief is still being revealed, text
    /// first and then card by card.
    private(set) var isRevealing = false

    /// Set to open the reps or weight picker for the Custom card; the
    /// screen presents it as a bottom sheet and clears it when it closes.
    var customPicker: SetValuePickerContext?
    /// The Custom card's numbers. They start at what the user does now,
    /// so the card is "no change" until one of them is edited.
    private var custom: (weight: Double, reps: Int)?

    /// The button under the cards shows once every card is on screen.
    var showsAdopt: Bool { !options.isEmpty && !isRevealing }

    /// The id of the card the Adopt button will plan. Nil until the user
    /// picks one: no card starts selected, not even the recommended one,
    /// so adopting is always the user's own choice.
    private(set) var selected: String?
    /// What the last Adopt did, in a sentence; nil before it, and again once
    /// another card is picked.
    private(set) var adoptedNote: String?
    /// What the user does now, "as is": the weight and reps of the latest
    /// session, or of the card adopted here since. A card matching it is
    /// no change, so it has nothing to adopt.
    ///
    /// It is the latest session and not the workout's stored plan, because
    /// that is what the user means by "what I do now": a workout can still
    /// say 20 kg after a session done at 21.25 kg. Only when the latest
    /// session has no single weight does the stored plan stand in.
    private var current: (weight: Double, reps: Int)?

    @ObservationIgnored @Injected(\.statsStore) private var statsStore
    @ObservationIgnored @Injected(\.exerciseStore) private var exerciseStore
    @ObservationIgnored @Injected(\.workoutStore) private var workoutStore
    @ObservationIgnored @Injected(\.coachAI) private var coachAI
    /// The facts `writeStory()` gives the cloud model for the brief
    /// `reload()` just built. Nil when this brief keeps its Swift text (too
    /// few sessions to analyse, or a next step that is already planned).
    @ObservationIgnored private var story: BriefFacts?

    @ObservationIgnored private var plans: [ProgressionOption] = []

    /// The latest snapshot of the brief the cloud model is writing, which
    /// `reveal()` shows a little at a time.
    @ObservationIgnored private var arrived: Brief?
    /// Whether the model has finished writing, and whether it failed.
    @ObservationIgnored private var streamEnded = false
    @ObservationIgnored private var streamFailed = false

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

    private var selectedOption: CoachOptionItem? {
        options.first { $0.id == selected }
    }

    /// True when the picked card is a change that can be planned: it has
    /// numbers, the exercise is one whose plan can be changed, and the card
    /// isn't what the user does already. The button then adopts; otherwise
    /// it leaves things as they are.
    var canAdopt: Bool {
        // Adopting makes the card "what the user does now" at once; the
        // button stays an Adopt button until its spinner is done.
        if isAdopting { return true }
        guard let option = selectedOption, canPlan, let weight = option.weight, let reps = option.reps else { return false }
        return !isCurrent(weight: weight, reps: reps)
    }

    /// "Adopt Step up", or "Leave as is" when there is nothing to adopt.
    var adoptTitle: String {
        guard canAdopt, let option = selectedOption else { return "Leave as is" }
        return "Adopt \(option.title)"
    }

    /// Under the button: what adopting changes, what it just did, or why
    /// there is nothing to adopt.
    var adoptCaption: String {
        if let adoptedNote { return adoptedNote }
        guard canPlan else { return "Adopting isn't available for this kind of exercise yet." }
        guard let option = selectedOption else {
            return "Pick an option to adopt it, or leave things as they are."
        }
        guard let weight = option.weight, let reps = option.reps else {
            return "This choice has no weight and reps to plan."
        }
        if isCurrent(weight: weight, reps: reps) {
            return "That's what you do now, so there's nothing to change."
        }
        return "Changes \(exerciseName) in every workout that has it. Logged workouts stay as they were."
    }

    /// Only a weighted lift's plan is a weight and reps.
    private var canPlan: Bool {
        exercise?.kind == .weightlifting
    }

    private func isCurrent(weight: Double, reps: Int) -> Bool {
        guard let current else { return false }
        return current.weight == weight && current.reps == reps
    }

    private var exercise: Exercise? {
        exerciseStore.exercise(id: exerciseID)
    }

    private var exerciseName: String {
        exercise?.name ?? "this exercise"
    }

    func reload() {
        let history = statsStore.history(ofExercise: exerciseID)
        current = currentPlan(latest: history.first)
        if custom == nil {
            custom = current
        }
        guard let suggestion = CoachEngine().suggestion(for: history) else {
            // The rules have nothing to say: too few sessions, or a kind of
            // exercise they don't cover (bodyweight, holds, mixed weights).
            // The cloud model can still analyse the sessions.
            options = []
            plans = []
            selected = nil
            adoptedNote = nil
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
        if !options.isEmpty, let customItem {
            options.append(customItem)
        }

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
            // Nothing is picked for the user; they pick, or leave it.
            if selectedOption == nil {
                selected = nil
            }
            adoptedNote = nil
            story = nil
            return
        }

        headline = headline(for: suggestion, fallback: text.title)
        let swiftParagraphs = [text.message] + lastTime
        show(swiftParagraphs)
        story = facts(for: history)
        // Nothing is picked for the user; a pick made before a reload stays.
        if selectedOption == nil {
            selected = nil
        }
    }

    /// Has the cloud model write the brief `reload()` built, and reveals
    /// it in order. Without a cloud model, or for a brief that keeps its
    /// Swift text, it only ends the loading state; the reason is printed
    /// to the debug console.
    ///
    /// Two things run side by side here. One listens to the model and
    /// keeps the latest snapshot of what it has written; the other
    /// (`reveal()`) puts that on screen at a pace a person can follow. They
    /// are kept apart because the model may deliver the whole brief in one
    /// piece, and the screen should still build up step by step.
    ///
    /// If the model fails, `reload()` puts Swift's brief back.
    func writeStory() async {
        guard let story else {
            debugPrint("not asking the cloud model: this brief keeps its Swift text (too few sessions, or the next step is already planned)")
            isLoading = false
            return
        }
        guard coachAI.writesBrief else {
            debugPrint("not asking the cloud model: \(coachAI.briefUnavailableNote ?? "none available")")
            isLoading = false
            return
        }
        isLoading = true
        isRevealing = true
        headline = "Pick your path"
        paragraphs = []
        options = []
        selected = nil
        adoptedNote = nil
        arrived = nil
        streamEnded = false
        streamFailed = false

        async let revealing: Void = reveal()
        do {
            for try await brief in coachAI.brief(for: story, model: model) {
                arrived = brief
            }
        } catch {
            streamFailed = true
        }
        streamEnded = true
        await revealing
    }

    /// Puts the model's brief on screen in reading order, whatever order
    /// and speed it arrives in:
    ///
    /// 1. Nothing but the loading dots until the analysis has its first
    ///    words.
    /// 2. The analysis, written out a few letters at a time. It never gets
    ///    ahead of what has arrived, and it catches up when the text comes
    ///    all at once.
    /// 3. Once the analysis is complete and fully written out, the cards,
    ///    one at a time. Each card builds itself (`fillIn(_:)`): its name
    ///    first, then its text written out, then its tags, growing as it
    ///    fills. A card starts once the model has finished it, so the
    ///    writing never has to wait mid-card. The first card is the
    ///    recommended one. None starts selected.
    /// 4. The user's own Custom card, which appears whole.
    /// 5. Last, the button under the cards (`showsAdopt`).
    private func reveal() async {
        var written = 0
        defer { isRevealing = false }
        while !Task.isCancelled {
            if streamFailed {
                // Swift's brief, exactly as it would have been without a model.
                reload()
                isLoading = false
                return
            }
            guard let arrived, !arrived.analysis.isEmpty else {
                if streamEnded { isLoading = false; return }
                try? await Task.sleep(for: .milliseconds(50))
                continue
            }
            isLoading = false

            let analysis = arrived.analysis
            if written < analysis.count {
                written = min(analysis.count, written + 3)
                paragraphs = [String(analysis.prefix(written))]
                try? await Task.sleep(for: .milliseconds(16))
                continue
            }
            // The analysis is finished once the model has moved on to the
            // choices, or stopped.
            guard !arrived.choices.isEmpty || streamEnded else {
                try? await Task.sleep(for: .milliseconds(30))
                continue
            }

            let next = options.count
            // A choice is finished once the model has started the one
            // after it, or stopped.
            let isFinished = arrived.choices.count > next + 1 || streamEnded
            if next < arrived.choices.count, isFinished {
                try? await Task.sleep(for: .milliseconds(next == 0 ? 250 : 350))
                await fillIn(item(for: arrived.choices[next]))
                continue
            }
            if streamEnded, next >= arrived.choices.count {
                // The user's own card comes last, after the coach's.
                try? await Task.sleep(for: .milliseconds(450))
                if let customItem {
                    options.append(customItem)
                    try? await Task.sleep(for: .milliseconds(450))
                }
                return
            }
            try? await Task.sleep(for: .milliseconds(30))
        }
    }

    /// Puts one of the coach's cards on screen and lets it build itself:
    /// first only its name and target, then its text a few letters at a
    /// time, then its tags. The card grows as each part arrives.
    private func fillIn(_ item: CoachOptionItem) async {
        let index = options.count
        options.append(item.filled(letters: 0, showsTags: false))
        try? await Task.sleep(for: .milliseconds(250))
        var written = 0
        while written < item.detail.count, !Task.isCancelled {
            written = min(item.detail.count, written + 3)
            options[index] = item.filled(letters: written, showsTags: false)
            try? await Task.sleep(for: .milliseconds(16))
        }
        if !item.tags.isEmpty {
            try? await Task.sleep(for: .milliseconds(150))
        }
        options[index] = item
    }

    /// Opens the picker for one of the Custom card's values, starting on
    /// its current number. The picker is the one workout creation uses; it
    /// is told about the exercise only, since no particular set is edited.
    func didTapCustomField(_ kind: CoachOptionField.Kind) {
        guard let custom else { return }
        customPicker = SetValuePickerContext(
            field: kind == .reps ? .reps : .weight,
            workoutExerciseID: exerciseID,
            setID: nil,
            exerciseName: exerciseName,
            setNumber: nil,
            exerciseKind: exercise?.kind ?? .weightlifting,
            loadMode: exercise?.loadMode,
            currentValue: kind == .reps ? Double(custom.reps) : custom.weight,
        )
    }

    /// Takes the value picked in the sheet into the Custom card and picks
    /// that card, since setting a number on it means wanting it.
    func applyCustomValue(_ edit: SetValueEdit) {
        customPicker = nil
        guard var custom else { return }
        switch edit.field {
        case .reps: custom.reps = Int(edit.value)
        case .weight: custom.weight = edit.value
        case .duration, .distance, .holdTime: return
        }
        self.custom = custom
        if let customItem, let index = options.firstIndex(where: { $0.id == customItem.id }) {
            options[index] = customItem
        }
        selected = customItem?.id
        adoptedNote = nil
    }

    func didSelect(_ id: String) {
        guard id != selected else { return }
        selected = id
        adoptedNote = nil
    }

    /// True for the moment after Adopt is tapped, while the button shows
    /// its spinner.
    private(set) var isAdopting = false

    /// Plans the picked card into every workout with this exercise, then
    /// waits a moment so the button can show that something happened.
    ///
    /// The workouts are changed straight away; the wait is only for the
    /// eye. A tap that changed the plan and instantly threw the screen
    /// away would leave the user unsure whether it took.
    ///
    /// - Returns: true when the card was adopted and the screen should now
    ///   close; false when there was nothing to adopt.
    func adopt() async -> Bool {
        guard !isAdopting, canAdopt, let option = selectedOption, let weight = option.weight, let reps = option.reps else {
            return false
        }
        isAdopting = true
        defer { isAdopting = false }
        let names = workoutStore.plan(exercise: exerciseID, weight: weight, reps: reps)
        current = (weight, reps)
        adoptedNote = names.isEmpty
            ? "No workout has \(exerciseName) right now, so nothing changed."
            : "\(exerciseName) is now \(load(weight)) × \(reps) in \(names.formatted(.list(type: .and)))."
        try? await Task.sleep(for: .seconds(1.2))
        return true
    }

    /// What the user does now: the latest session's weight and reps. When
    /// that session had no single weight, the workouts' stored plan stands
    /// in, as long as every workout that plans the exercise agrees.
    private func currentPlan(latest: ExerciseSessionLog?) -> (weight: Double, reps: Int)? {
        if let latest, let weight = latest.straightWeight {
            return (weight, latest.targetReps)
        }
        let planned = workoutStore.plans(ofExercise: exerciseID)
        guard let first = planned.first, planned.allSatisfy({ $0.weight == first.weight && $0.reps == first.reps }) else {
            return nil
        }
        return (first.weight, first.reps)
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

    /// The card for the user's own numbers: "Custom · 21.25 kg /side × 8",
    /// with a button for reps and one for weight. Nil when the exercise's
    /// plan can't be changed from here, or there is no weight to start
    /// from.
    private var customItem: CoachOptionItem? {
        guard canPlan, let custom else { return nil }
        return CoachOptionItem(
            letter: "D",
            accent: .custom,
            title: "Custom",
            target: "\(load(custom.weight)) × \(custom.reps)",
            subtitle: nil,
            detail: "Add your own:",
            tags: [],
            weight: custom.weight,
            reps: custom.reps,
            fields: [
                CoachOptionField(kind: .reps, title: "\(custom.reps) reps"),
                CoachOptionField(kind: .weight, title: load(custom.weight)),
            ],
        )
    }

    /// One of the model's choices as a card. Its slot decides its letter
    /// and colour, the same on every brief: A and gold for the recommended
    /// choice, B and red for the harder one, C and green for the
    /// alternative. "Recommended" is added here; the other tags are the
    /// model's.
    private func item(for choice: BriefChoice) -> CoachOptionItem {
        let tags = choice.tags.reduce(into: [BriefTag]()) { unique, tag in
            if !unique.contains(tag) { unique.append(tag) }
        }
        let (letter, accent): (String, CoachOptionAccent) = switch choice.slot {
        case .recommended: ("A", .strength)
        case .harder: ("B", .risky)
        case .alternative: ("C", .muscle)
        }
        let recommended = choice.slot == .recommended ? [CoachOptionTag(title: "Recommended", style: .recommended)] : []
        return CoachOptionItem(
            letter: letter,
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
            weight: choice.weight,
            reps: choice.reps,
        )
    }

    private func item(for plan: ProgressionOption, recommended: ProgressionOptionKind, topReps: Int?) -> CoachOptionItem {
        let isRecommended = plan.kind == recommended
        let recommendedTag = isRecommended ? [CoachOptionTag(title: "Recommended", style: .recommended)] : []
        switch plan.kind {
        case .loadJump:
            return CoachOptionItem(
                letter: "A",
                accent: .strength,
                title: "Load jump",
                target: target(of: plan),
                subtitle: "Add weight, let reps drop",
                detail: "The biggest strength step. Reps build back to \(plan.reps + ProgressionOptions.loadJumpRepDrop) over the next few weeks.",
                tags: recommendedTag + [CoachOptionTag(title: "Best for strength", style: .strength)],
                weight: plan.weight,
                reps: plan.reps,
            )
        case .holdReps:
            return CoachOptionItem(
                letter: "B",
                accent: .risky,
                title: "Hold reps",
                target: target(of: plan),
                subtitle: "Add weight, keep your reps",
                detail: "The fastest progress when it works, and the most likely to end in missed sets. Only on a fresh day.",
                tags: recommendedTag + [CoachOptionTag(title: "Aggressive", style: .risky)],
                weight: plan.weight,
                reps: plan.reps,
            )
        case .repClimb:
            let goal = max(topReps ?? 0, plan.reps + 1)
            return CoachOptionItem(
                letter: "C",
                accent: .muscle,
                title: "Rep climb",
                target: target(of: plan),
                subtitle: "Keep weight, add reps",
                detail: "Easiest on joints and recovery. Add weight once you reach \(goal) clean reps.",
                tags: recommendedTag + [CoachOptionTag(title: "Best for muscle", style: .muscle)],
                weight: plan.weight,
                reps: plan.reps,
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
