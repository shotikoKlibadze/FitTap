#if DEBUG
import NavigatorUI
import SwiftUI

enum CoachModelPickerScreenDestination: NavigationDestination {
    /// The coach's brief on the exercise, written by the picked model.
    case coachAnalysis(exerciseID: UUID, model: CoachCloudModelChoice)

    var body: some View {
        switch self {
        case .coachAnalysis(let exerciseID, let model): CoachAnalysisScreen(exerciseID: exerciseID, model: model)
        }
    }

    var method: NavigationMethod {
        switch self {
        case .coachAnalysis: .push
        }
    }
}
#endif
