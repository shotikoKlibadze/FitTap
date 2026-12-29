import FactoryKit
import Foundation

/// A workout being done. Every check and every changed value is saved to the
/// session as it happens; finishing stamps the end time. Ending it early
/// throws the session away: one started just now is removed, a planned one
/// goes back to planned with nothing logged.
///
/// The Watch can work on the same session at the same time
/// (`LiveWorkoutManager`): its taps arrive as changes to the stored session,
/// which this model follows, and it can finish or end the workout too.
@MainActor
@Observable
final class WorkoutSessionScreenModel {
    var destination: WorkoutSessionScreenDestination?
    /// The set whose reps or weight is being picked; non-nil shows the sheet.
    var setValuePicker: SetValuePickerContext?
    /// The ✕ has opened into "End this workout?".
    var isConfirmingExit = false
    /// "Edit" from the ⋯ menu: exercises can be added, swiped away or
    /// reordered, and sets added.
    var isEditing = false
    var exercises: [WorkoutExercise] = [] {
        didSet {
            guard !isApplyingStore else { return }
            save()
        }
    }
    /// The Watch finished or ended the workout; the screen closes.
    private(set) var endedElsewhere: EndedElsewhere?
    private(set) var title = ""
    private(set) var color: WorkoutColor = .green
    private(set) var startedAt = Date.now
    /// The last time each exercise was done before this session, by
    /// exercise id. Exercises done for the first time have none.
    private(set) var previous: [UUID: PreviousLog] = [:]
    /// The rounds the last time each AMRAP block was done, by the block's
    /// workout exercise id. Only the same AMRAP counts: same time, moves,
    /// reps and loads.
    private(set) var previousRounds: [UUID: Int] = [:]
    private var type: WorkoutType = .strength

    private let sessionID: UUID
    /// Created by tapping Start, rather than planned beforehand.
    private let startedFresh: Bool
    /// Taking the stored session's exercises, which needn't be saved back.
    private var isApplyingStore = false
    /// Finished or ended here: the stored session's end is this screen's own.
    private var isClosing = false
    private var hasAppeared = false

    @ObservationIgnored
    @Injected(\.workoutSessionStore) private var sessionStore
    @ObservationIgnored
    @Injected(\.exerciseStore) private var exerciseStore
    @ObservationIgnored
    @Injected(\.workoutStore) private var workoutStore
    @ObservationIgnored
    @Injected(\.statsStore) private var statsStore
    @ObservationIgnored
    @Injected(\.liveWorkoutManager) private var liveWorkout

    init(sessionID: UUID, startedFresh: Bool) {
        self.sessionID = sessionID
        self.startedFresh = startedFresh
        guard let session = sessionStore.session(id: sessionID) else { return }
        title = session.workout.name
        color = session.workout.color
        type = session.workout.type
        startedAt = session.startedAt ?? .now
        exercises = session.workout.exercises
        loadPrevious()
    }

    /// Once, when the screen first shows: not in `init`, which SwiftUI
    /// reruns whenever the parent redraws. Links the workout to the Watch
    /// (or records it here) and starts following the stored session.
    func didAppear() {
        guard !hasAppeared else { return }
        hasAppeared = true
        followStore()
        guard let session = sessionStore.session(id: sessionID), session.startedAt != nil, session.endedAt == nil else { return }
        liveWorkout.begin(sessionID: sessionID)
    }

    /// Takes changes made to the stored session from elsewhere (the Watch):
    /// sets checked there show here, and the Watch finishing or ending the
    /// workout closes this screen.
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
        guard session.endedAt == nil else {
            isClosing = true
            endedElsewhere = .finished
            return
        }
        guard session.workout.exercises != exercises else { return }
        isApplyingStore = true
        exercises = session.workout.exercises
        isApplyingStore = false
    }

    // MARK: - Health

    /// Beats per minute now, while this workout is recorded; nil without a
    /// heart-rate sensor or permission.
    var heartRate: Double? {
        liveWorkout.sessionID == sessionID ? liveWorkout.heartRate : nil
    }

    /// Active kilocalories so far, while this workout is recorded.
    var activeEnergy: Double? {
        liveWorkout.sessionID == sessionID ? liveWorkout.activeEnergy : nil
    }

    /// Reads the last time each exercise was done before this session, for
    /// the cards' "Previous" line. Once at the start and again when
    /// exercises are added — not on every check.
    private func loadPrevious() {
        let catalog = catalog
        var result: [UUID: PreviousLog] = [:]
        for exerciseID in Set(exercises.map(\.exerciseID)) {
            guard
                let exercise = catalog[exerciseID],
                let log = statsStore.history(ofExercise: exerciseID).first(where: { $0.sessionID != sessionID })
            else { continue }
            result[exerciseID] = PreviousLog(log, exercise: exercise)
        }
        previous = result
        loadPreviousRounds()
    }

    /// The newest finished session that logged the same AMRAP gives each
    /// block its "Last: 7 rounds".
    private func loadPreviousRounds() {
        let blocks = exercises.filter { $0.amrap != nil }
        guard !blocks.isEmpty else {
            previousRounds = [:]
            return
        }
        let logged = sessionStore.sessions
            .filter { $0.id != sessionID && $0.endedAt != nil }
            .sorted { ($0.endedAt ?? .distantPast) > ($1.endedAt ?? .distantPast) }
            .flatMap { $0.workout.exercises.compactMap(\.amrap) }
            .filter { $0.rounds != nil }
        var result: [UUID: Int] = [:]
        for block in blocks {
            guard let amrap = block.amrap else { continue }
            result[block.id] = logged.first { $0.hasSameRecipe(as: amrap) }?.rounds
        }
        previousRounds = result
    }

    /// Catalog lookup for the cards — exercises are referenced by id.
    var catalog: [UUID: Exercise] {
        Dictionary(uniqueKeysWithValues: exerciseStore.exercises.map { ($0.id, $0) })
    }

    // MARK: - Progress

    private var setCount: Int {
        exercises.reduce(0) { $0 + $1.sets.count }
    }

    private var loggedCount: Int {
        exercises.reduce(0) { $0 + $1.sets.filter { $0.loggedAt != nil }.count }
    }

    private var amrapBlocks: [AMRAPEntry] {
        exercises.compactMap(\.amrap)
    }

    /// Sets logged out of all sets, with each AMRAP block counting as one
    /// more step: done once its rounds are confirmed.
    var progress: Double {
        let steps = setCount + amrapBlocks.count
        let done = loggedCount + amrapBlocks.count { $0.rounds != nil }
        return steps == 0 ? 0 : Double(done) / Double(steps)
    }

    /// An AMRAP's clock is running until then; nil when none is. The
    /// screen stays awake for it, since the block is tapped once a round.
    var amrapRunsUntil: Date? {
        amrapBlocks.compactMap(\.run?.endsAt).max()
    }

    /// "3 of 7 sets".
    var progressTitle: String {
        "\(loggedCount) of \(setCount) sets"
    }

    /// "2 exercises left" — exercises with a set still to log, and AMRAP
    /// blocks without a result. Cardio has no sets to log yet, so it doesn't
    /// count. While an AMRAP's clock is going, it says so.
    var progressSubtitle: String {
        if amrapBlocks.contains(where: { $0.run?.endsAt != nil || $0.run?.secondsLeft != nil }) {
            return "AMRAP running"
        }
        let left = exercises.filter { $0.sets.contains { $0.loggedAt == nil } }.count
            + amrapBlocks.count { $0.rounds == nil }
        switch left {
        case 0: return "All sets done"
        case 1: return "1 exercise left"
        default: return "\(left) exercises left"
        }
    }

    // MARK: - Intents

    func didTapReps(workoutExerciseID: UUID, setID: UUID) {
        openPicker(.reps, workoutExerciseID: workoutExerciseID, setID: setID)
    }

    func didTapWeight(workoutExerciseID: UUID, setID: UUID) {
        openPicker(.weight, workoutExerciseID: workoutExerciseID, setID: setID)
    }

    func didTapDuration(workoutExerciseID: UUID) {
        openCardioPicker(.duration, workoutExerciseID: workoutExerciseID)
    }

    func didTapDistance(workoutExerciseID: UUID) {
        openCardioPicker(.distance, workoutExerciseID: workoutExerciseID)
    }

    /// The ✦ button on an exercise card opens that exercise's progress.
    func didTapSuggestion(exerciseID: UUID) {
        destination = .exerciseProgress(exerciseID)
    }

    func didTapAddExercise() {
        // A cardio workout goes straight to cardio activities.
        destination = .addExercise(type == .cardio ? .cardio : .all)
    }

    /// Each picked exercise arrives with a starter set (see `add(_:from:)`).
    func addExercises(_ ids: [UUID]) {
        exercises.add(ids, from: catalog)
        loadPrevious()
    }

    /// Drops the exercise, logged sets and all, and renumbers the rest.
    func removeExercise(_ id: UUID) {
        var remaining = exercises.filter { $0.id != id }
        for index in remaining.indices {
            remaining[index].order = index
        }
        // One assignment, so it saves once.
        exercises = remaining
    }

    /// Writes a value picked in the set value picker and closes the picker.
    func applySetValue(_ edit: SetValueEdit) {
        setValuePicker = nil
        exercises.apply(edit)
    }

    /// Nothing logged yet means nothing to lose — leaving needn't ask.
    var hasLoggedSets: Bool {
        // An AMRAP being counted, or already confirmed, is logged work too.
        loggedCount > 0 || amrapBlocks.contains { $0.rounds != nil || $0.run != nil }
    }

    /// "You've logged 3 of 7 sets. Unfinished workouts aren't saved."
    var exitMessage: String {
        "You've logged \(loggedCount) of \(setCount) sets. Unfinished workouts aren't saved."
    }

    /// Throws the session away: removed if it was started just now, back to
    /// planned — nothing logged, not started — if it was planned.
    func discard() {
        isClosing = true
        if startedFresh {
            sessionStore.remove(id: sessionID)
            return
        }
        guard var session = sessionStore.session(id: sessionID) else { return }
        for exercise in session.workout.exercises.indices {
            for set in session.workout.exercises[exercise].sets.indices {
                session.workout.exercises[exercise].sets[set].loggedAt = nil
                session.workout.exercises[exercise].sets[set].failed = false
            }
            session.workout.exercises[exercise].amrap?.resetRun()
        }
        session.startedAt = nil
        sessionStore.update(session)
    }

    /// The workout this session came from ("Leg Day"), if it still exists.
    private var generalWorkout: WorkoutTemplate? {
        sessionStore.session(id: sessionID).flatMap { workoutStore.template(id: $0.workout.id) }
    }

    /// Reps, weights, sets or order changed during the workout compared with
    /// the workout's own plan — Finish asks whether to keep them for it.
    var hasChangedPlan: Bool {
        guard let generalWorkout else { return false }
        var done = generalWorkout
        done.exercises = exercises
        return !generalWorkout.hasSamePlan(as: done)
    }

    /// Stamps the end — the session counts as done from here on. With
    /// `updatingWorkout`, the workout itself takes this session's plan
    /// (values, not what was logged), and the days following it show it.
    func finish(updatingWorkout: Bool = false) {
        isClosing = true
        settleOpenAMRAPs()
        guard var session = sessionStore.session(id: sessionID) else { return }
        session.endedAt = .now
        sessionStore.update(session)
        if updatingWorkout, var workout = generalWorkout {
            workout.exercises = exercises
            workoutStore.update(workout.asPlan())
        }
    }

    // MARK: - Helpers

    /// An AMRAP still counting when the workout is finished keeps the rounds
    /// it has; one with nothing counted goes back to not done.
    private func settleOpenAMRAPs() {
        var settled = exercises
        for index in settled.indices {
            guard let run = settled[index].amrap?.run else { continue }
            if run.rounds > 0 {
                settled[index].amrap?.confirm()
            } else {
                settled[index].amrap?.resetRun()
            }
        }
        // One assignment, so it saves once — and only if something changed.
        if settled != exercises { exercises = settled }
    }

    private func save() {
        guard var session = sessionStore.session(id: sessionID) else { return }
        session.workout.exercises = exercises
        sessionStore.update(session)
    }

    /// Reps or weight of a set — or, on an AMRAP card, of the move whose id
    /// arrives as `setID`.
    private func openPicker(_ field: SetValuePickerContext.Field, workoutExerciseID: UUID, setID: UUID) {
        guard let workoutExercise = exercises.first(where: { $0.id == workoutExerciseID }) else { return }
        guard workoutExercise.amrap == nil else {
            setValuePicker = .amrapMove(field, of: workoutExercise, moveID: setID, catalog: catalog)
            return
        }
        guard let exercise = catalog[workoutExercise.exerciseID] else { return }
        setValuePicker = .set(field, of: workoutExercise, setID: setID, exercise: exercise)
    }

    /// A cardio exercise's duration or distance — or an AMRAP block's time.
    private func openCardioPicker(_ field: SetValuePickerContext.Field, workoutExerciseID: UUID) {
        guard let workoutExercise = exercises.first(where: { $0.id == workoutExerciseID }) else { return }
        guard workoutExercise.amrap == nil else {
            setValuePicker = .amrapMinutes(of: workoutExercise)
            return
        }
        guard let exercise = catalog[workoutExercise.exerciseID] else { return }
        setValuePicker = .cardio(field, of: workoutExercise, exercise: exercise)
    }
}
