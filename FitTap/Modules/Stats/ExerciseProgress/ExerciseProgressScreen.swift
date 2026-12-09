import DesignSystem
import NavigatorUI
import SwiftUI

struct ExerciseProgressScreen: View {
    @State private var screenModel: ExerciseProgressScreenModel
    @Environment(\.navigator) private var navigator

    init(exerciseID: UUID) {
        _screenModel = State(initialValue: ExerciseProgressScreenModel(exerciseID: exerciseID))
    }

    var body: some View {
        ExerciseProgressView(
            showsCoachAnalysis: screenModel.showsCoachAnalysis,
            isCoachAvailable: screenModel.isCoachAvailable,
            personalBest: screenModel.personalBest,
            chartBars: screenModel.chartBars,
            sessions: screenModel.sessions,
            onTapCoachAnalysis: screenModel.didTapCoachAnalysis,
        )
        .navigate(to: $screenModel.destination)
        // Read on first show and whenever a session is saved.
        .task(id: screenModel.dataRevision) {
            screenModel.reload()
        }
        .appToolbar(
            title: screenModel.title,
            leading: AppToolbarButton(.back, action: handleBack),
        )
    }

    private func handleBack() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
