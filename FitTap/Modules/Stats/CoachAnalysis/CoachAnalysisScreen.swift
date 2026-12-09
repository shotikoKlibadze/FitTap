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
            isLoading: screenModel.isLoading,
            headline: screenModel.headline,
            paragraphs: screenModel.paragraphs,
            options: screenModel.options,
            selected: screenModel.selected,
            showsAdopt: screenModel.showsAdopt,
            adoptTitle: screenModel.adoptTitle,
            canAdopt: screenModel.canAdopt,
            isAdopting: screenModel.isAdopting,
            adoptCaption: screenModel.adoptCaption,
            onSelect: screenModel.didSelect,
            onTapCustomField: screenModel.didTapCustomField,
            onTapAdopt: handleAdopt,
            // Nothing to undo: leaving is all "as is" takes.
            onTapLeaveAsIs: handleBack,
        )
        // Read on first show and whenever a session is saved.
        .task(id: screenModel.dataRevision) {
            screenModel.reload()
            await screenModel.writeStory()
        }
        // The same picker sheet workout creation uses for reps and weight.
        .bottomSheet(item: $screenModel.customPicker, height: { _ in SetValuePickerMetrics.sheetHeight }) { context in
            SetValuePickerScreen(context: context, onPick: screenModel.applyCustomValue)
        }
        // While the brief is loading the screen is only the dots: no
        // title and no back button. Swiping from the edge still goes back.
        .appToolbar(
            title: screenModel.isLoading ? nil : screenModel.title,
            leading: screenModel.isLoading ? nil : AppToolbarButton(.back, action: handleBack),
        )
    }

    /// Adopts the picked card, lets the button show that for a moment,
    /// then goes back to the screen this one came from.
    private func handleAdopt() {
        Task {
            guard await screenModel.adopt() else { return }
            navigator.back()
        }
    }

    private func handleBack() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
