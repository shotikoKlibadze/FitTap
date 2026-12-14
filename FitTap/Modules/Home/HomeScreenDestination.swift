import NavigatorUI
import SwiftUI

enum HomeScreenDestination: NavigationDestination {
    /// A planned or missed session's workout; the source says which.
    case workout(UUID, WorkoutScreenSource)
    /// A finished session, as History shows it.
    case workoutDetails(sessionID: UUID)
    /// "New workout" from the plan sheet.
    case newWorkout

    var body: some View {
        switch self {
        case .workout(let id, let source): WorkoutScreen(workoutID: id, source: source)
        case .newWorkout: WorkoutScreen()
        case .workoutDetails(let sessionID): WorkoutDetailsScreen(sessionID: sessionID)
        }
    }

    var method: NavigationMethod {
        switch self {
        case .workout, .newWorkout, .workoutDetails: .push
        }
    }
}
