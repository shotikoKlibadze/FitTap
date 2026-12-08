import DesignSystem
import NavigatorUI
import SwiftUI

/// The coach's brief on one exercise, pushed from its suggestion card.
struct CoachAnalysisScreen: View {
    @State private var screenModel: CoachAnalysisScreenModel
    @Environment(\.navigator) private var navigator

    /// - Parameter model: the cloud model that writes the brief; nil for
    ///   the standard one. Only the debug model picker passes one.
    init(exerciseID: UUID, model: CoachCloudModelChoice? = nil) {
        _screenModel = State(initialValue: CoachAnalysisScreenModel(exerciseID: exerciseID, model: model))
    }

    var body: some View {
        CoachAnalysisView(
            headline: screenModel.headline,
            paragraphs: screenModel.paragraphs,
            options: screenModel.options,
            selected: screenModel.selected,
            showsAdopt: screenModel.showsAdopt,
            adoptTitle: screenModel.adoptTitle,
            canAdopt: screenModel.canAdopt,
            adoptCaption: screenModel.adoptCaption,
            onSelect: screenModel.didSelect,
            onTapAdopt: screenModel.didTapAdopt,
            // Nothing to undo: leaving is all "as is" takes.
            onTapLeaveAsIs: handleBack,
        )
        // Read on first show and whenever a session is saved.
        .task(id: screenModel.dataRevision) {
            screenModel.reload()
            await screenModel.writeStory()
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
