import NavigatorUI
import SwiftUI

enum HistoryScreenDestination: NavigationDestination {
    /// A missed workout from the list: its plan, which can still move.
    case workout(UUID, WorkoutScreenSource)
    /// A done workout: its time, heart rate, calories and effort.
    case workoutDetails(sessionID: UUID)

    var body: some View {
        switch self {
        case .workout(let id, let source): WorkoutScreen(workoutID: id, source: source)
        case .workoutDetails(let sessionID): WorkoutDetailsScreen(sessionID: sessionID)
        }
    }

    var method: NavigationMethod {
        switch self {
        case .workout, .workoutDetails: .push
        }
    }
}
