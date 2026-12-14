import NavigatorUI
import SwiftUI

enum CardioSessionsScreenDestination: NavigationDestination {
    /// A finished cardio session, as History shows it.
    case workoutDetails(sessionID: UUID)

    var body: some View {
        switch self {
        case .workoutDetails(let sessionID): WorkoutDetailsScreen(sessionID: sessionID)
        }
    }

    var method: NavigationMethod {
        switch self {
        case .workoutDetails: .push
        }
    }
}
