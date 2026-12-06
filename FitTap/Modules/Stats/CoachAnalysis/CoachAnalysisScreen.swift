import DesignSystem
import NavigatorUI
import SwiftUI

/// The coach's brief on one exercise, pushed from its suggestion card.
struct CoachAnalysisScreen: View {
    @State private var screenModel: CoachAnalysisScreenModel
    @Environment(\.navigator) private var navigator

    init(exerciseID: UUID) {
        _screenModel = State(initialValue: CoachAnalysisScreenModel(exerciseID: exerciseID))
    }

    var body: some View {
        CoachAnalysisView(
            headline: screenModel.headline,
            paragraphs: screenModel.paragraphs,
            options: screenModel.options,
            selected: screenModel.selected,
            adoptTitle: screenModel.adoptTitle,
            canAdopt: screenModel.canAdopt,
            adoptCaption: screenModel.adoptCaption,
            onSelect: screenModel.didSelect,
            onTapAdopt: screenModel.didTapAdopt,
        )
        // Read on first show and whenever a session is saved.
        .task(id: screenModel.dataRevision) {
            screenModel.reload()
        }
        .appToolbar(
            title: "Coach's brief",
            leading: AppToolbarButton(.back, action: handleBack),
        )
    }

    private func handleBack() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
