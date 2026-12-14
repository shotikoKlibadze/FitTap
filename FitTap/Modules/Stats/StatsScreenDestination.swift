import NavigatorUI
import SwiftUI

enum StatsScreenDestination: NavigationDestination {
    /// One exercise's progression: personal best and recent sessions.
    case exerciseProgress(UUID)
    /// Every logged exercise — the Progression section's "See All".
    case progression
    /// One month's workouts: the month containing this date.
    case history(Date)
    /// Every workout ever done — the History section's "See All".
    case allHistory
    /// Every finished cardio session — tapping the Cardio card.
    case cardio

    var body: some View {
        switch self {
        case .exerciseProgress(let id): ExerciseProgressScreen(exerciseID: id)
        case .progression: ProgressionScreen()
        case .history(let month): HistoryScreen(month: month)
        case .allHistory: AllHistoryScreen()
        case .cardio: CardioSessionsScreen()
        }
    }

    var method: NavigationMethod {
        switch self {
        case .exerciseProgress, .progression, .history, .allHistory, .cardio: .push
        }
    }
}
