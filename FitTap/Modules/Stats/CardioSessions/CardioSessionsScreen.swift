import DesignSystem
import NavigatorUI
import SwiftUI

/// Every cardio session the user has finished, one row each, opened from
/// the Cardio card on Stats. A row opens that workout's details.
struct CardioSessionsScreen: View {
    @State private var screenModel = CardioSessionsScreenModel()
    @Environment(\.navigator) private var navigator

    var body: some View {
        CardioSessionsView(sections: screenModel.sections, onTapSession: screenModel.didTapSession)
            // Read on first show and whenever a session is saved.
            .task(id: screenModel.dataRevision) {
                screenModel.reload()
            }
            .navigate(to: $screenModel.destination)
            .appToolbar(
                title: "Cardio",
                leading: AppToolbarButton(.back, action: handleBack),
            )
    }

    private func handleBack() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
