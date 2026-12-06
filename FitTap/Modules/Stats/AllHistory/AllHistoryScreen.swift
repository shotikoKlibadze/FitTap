import DesignSystem
import NavigatorUI
import SwiftUI

/// Every workout ever done, opened from "See All" on the History card.
/// Not built yet: only a "coming soon" note. It holds no state, so it has
/// no screen model until it does.
struct AllHistoryScreen: View {
    @Environment(\.navigator) private var navigator

    var body: some View {
        AllHistoryView()
            .appToolbar(
                title: "History",
                leading: AppToolbarButton(.back, action: handleBack),
            )
    }

    private func handleBack() {
        // Back one pushed screen; at the root of a sheet or cover, close it.
        navigator.back()
    }
}
