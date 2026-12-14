import DesignSystem
import NavigatorUI
import SwiftUI

/// A finished workout opened from History: what it took, each exercise
/// and how it felt, and the new bests set in it. The workout's name is the screen's own big title, so
/// the toolbar shows only the back button.
struct WorkoutDetailsScreen: View {
    @State private var screenModel: WorkoutDetailsScreenModel
    @Environment(\.navigator) private var navigator

    init(sessionID: UUID) {
        _screenModel = State(initialValue: WorkoutDetailsScreenModel(sessionID: sessionID))
    }

    var body: some View {
        WorkoutDetailsView(
            name: screenModel.name,
            color: screenModel.color,
            dateLine: screenModel.dateLine,
            tiles: screenModel.tiles,
            exercises: screenModel.exercises,
            run: screenModel.run,
            newBests: screenModel.newBests,
        )
        .appToolbar(
            title: nil,
            leading: AppToolbarButton(.back, action: handleBack),
        )
    }

    private func handleBack() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
