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
            planCard: screenModel.planCard,
            onTapCoachAnalysis: screenModel.didTapCoachAnalysis,
            onTapPlanReps: screenModel.didTapPlanReps,
            onTapPlanWeight: screenModel.didTapPlanWeight,
            onTapAdopt: handleAdopt,
        )
        .navigate(to: $screenModel.destination)
        // The same picker sheet workout creation uses for reps and weight.
        .bottomSheet(item: $screenModel.planPicker, height: { _ in SetValuePickerMetrics.sheetHeight }) { context in
            SetValuePickerScreen(context: context, onPick: screenModel.applyPlanValue)
        }
        // Read on first show and whenever a session is saved.
        .task(id: screenModel.dataRevision) {
            screenModel.reload()
        }
        .appToolbar(
            title: screenModel.title,
            leading: AppToolbarButton(.back, action: handleBack),
        )
    }

    private func handleAdopt() {
        Task { await screenModel.adopt() }
    }

    private func handleBack() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
