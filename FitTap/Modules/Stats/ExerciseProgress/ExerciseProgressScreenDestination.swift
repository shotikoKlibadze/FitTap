import NavigatorUI
import SwiftUI

enum ExerciseProgressScreenDestination: NavigationDestination {
    /// The coach's deeper look at this exercise, opened from the suggestion.
    case coachAnalysis(exerciseID: UUID)
    #if DEBUG
    /// Debug only: pick which cloud model writes the brief, on the way to it.
    case coachModelPicker(exerciseID: UUID)
    #endif

    var body: some View {
        switch self {
        case .coachAnalysis(let exerciseID): CoachAnalysisScreen(exerciseID: exerciseID)
        #if DEBUG
        case .coachModelPicker(let exerciseID): CoachModelPickerScreen(exerciseID: exerciseID)
        #endif
        }
    }

    var method: NavigationMethod {
        switch self {
        case .coachAnalysis: .push
        #if DEBUG
        case .coachModelPicker: .push
        #endif
        }
    }
}
