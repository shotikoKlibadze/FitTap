import NavigatorUI
import SwiftUI

enum WorkoutScreenDestination: NavigationDestination {
    /// Opens on the given filter chip; `amrap` says whether its AMRAP mode
    /// is offered.
    case addExercise(AddExerciseFilter, amrap: AddExerciseAMRAP)
    /// An exercise's progress and the coach's suggestion, from its card's ✦
    /// button, with the coach's brief one level further.
    case exerciseProgress(UUID)
    /// The workout being done — a mode of its own, over everything.
    /// `startedFresh`: created by tapping Start rather than planned before.
    case session(UUID, startedFresh: Bool)
    /// A cardio workout being done: the run screen, in place of the
    /// exercise cards.
    case cardioSession(UUID, startedFresh: Bool)

    var body: some View {
        switch self {
        case .addExercise(let filter, let amrap): AddExerciseScreen(filter: filter, amrap: amrap)
        case .exerciseProgress(let id): ExerciseProgressScreen(exerciseID: id)
        case .session(let id, let startedFresh): WorkoutSessionScreen(sessionID: id, startedFresh: startedFresh)
        case .cardioSession(let id, let startedFresh): CardioWorkoutSessionScreen(sessionID: id, startedFresh: startedFresh)
        }
    }

    var method: NavigationMethod {
        switch self {
        case .addExercise, .exerciseProgress: .push
        case .session, .cardioSession: .managedCover
        }
    }
}
