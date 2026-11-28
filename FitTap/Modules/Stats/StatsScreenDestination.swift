import NavigatorUI
import SwiftUI

enum StatsScreenDestination: NavigationDestination {
    /// One exercise's progression: personal best and recent sessions.
    case exerciseProgress(UUID)
    /// Every logged exercise — the Progression section's "See All".
    case progression
    /// Workouts month by month, opened on the month containing this date.
    case history(Date)

    var body: some View {
        switch self {
        case .exerciseProgress(let id): ExerciseProgressScreen(exerciseID: id)
        case .progression: ProgressionScreen()
        case .history(let month): HistoryScreen(month: month)
        }
    }

    var method: NavigationMethod {
        switch self {
        case .exerciseProgress, .progression, .history: .push
        }
    }
}
