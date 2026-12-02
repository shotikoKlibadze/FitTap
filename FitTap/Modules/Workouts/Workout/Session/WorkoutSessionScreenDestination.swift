import NavigatorUI
import SwiftUI

enum WorkoutSessionScreenDestination: NavigationDestination {
    /// Adding exercises mid-workout; opens on the given filter chip.
    case addExercise(AddExerciseFilter)
    /// An exercise's progress and the coach's suggestion, from its card's ✦
    /// button, with the coach's brief one level further.
    case exerciseProgress(UUID)

    var body: some View {
        switch self {
        case .addExercise(let filter): AddExerciseScreen(filter: filter)
        case .exerciseProgress(let id): ExerciseProgressScreen(exerciseID: id)
        }
    }

    var method: NavigationMethod {
        switch self {
        case .addExercise, .exerciseProgress: .push
        }
    }
}
