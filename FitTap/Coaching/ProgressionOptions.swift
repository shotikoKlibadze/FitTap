import Foundation

/// Works out the three ways forward (`ProgressionOption`) from an
/// exercise's latest session, and which one the coach recommends.
///
/// Like the rules, this is plain Swift: every number comes from the logged
/// sets and one weight step, never from a model.
enum ProgressionOptions {
    /// One step on the weight picker, as entered (per side, per hand…).
    static let weightStep = 2.5
    /// How far the reps drop on a load jump, before building back up.
    static let loadJumpRepDrop = 2

    /// The suggestions that move an exercise forward. Only these get
    /// options; "stay", "hold it" and "hard but done" don't change the plan.
    static func offersOptions(_ suggestion: Suggestion) -> Bool {
        switch suggestion {
        case .addWeight, .tryHeavier, .addReps: true
        case .stay, .stayUntilClean, .repeatUntilEasier, .newWeight, .settleIn: false
        }
    }

    /// - Parameters:
    ///   - history: The exercise's sessions, newest first.
    ///   - suggestion: What the rules decided for it.
    /// - Returns: The three options, in display order; empty when the
    ///   suggestion doesn't move the exercise forward or the latest session
    ///   wasn't a straight one.
    static func options(for history: [ExerciseSessionLog], suggestion: Suggestion) -> [ProgressionOption] {
        guard
            offersOptions(suggestion),
            let latest = history.first,
            let weight = latest.straightWeight
        else { return [] }
        let reps = latest.targetReps
        return ProgressionOptionKind.allCases.map { kind in
            switch kind {
            case .loadJump:
                ProgressionOption(kind: kind, weight: weight + weightStep, reps: max(1, reps - loadJumpRepDrop))
            case .holdReps:
                ProgressionOption(kind: kind, weight: weight + weightStep, reps: reps)
            case .repClimb:
                ProgressionOption(kind: kind, weight: weight, reps: reps + 1)
            }
        }
    }

    /// The plan that already moves past the latest session, if the user has
    /// made one: heavier than it, or as heavy for more reps. Then the next
    /// step is taken and the coach shouldn't offer it again. Nil when the
    /// suggestion doesn't move forward, or nothing is planned ahead.
    ///
    /// - Parameters:
    ///   - history: The exercise's sessions, newest first.
    ///   - suggestion: What the rules decided for it.
    ///   - plans: How the workouts plan it now (`WorkoutStore.plans(ofExercise:)`).
    static func plannedAhead(of history: [ExerciseSessionLog], suggestion: Suggestion, plans: [ExercisePlan]) -> ExercisePlan? {
        guard
            offersOptions(suggestion),
            let latest = history.first,
            let weight = latest.straightWeight
        else { return nil }
        let reps = latest.targetReps
        return plans.first { $0.weight > weight || ($0.weight == weight && $0.reps > reps) }
    }

    /// "Add reps" points to the rep climb; every other forward suggestion
    /// to the load jump.
    static func recommended(for suggestion: Suggestion) -> ProgressionOptionKind {
        suggestion == .addReps ? .repClimb : .loadJump
    }
}
