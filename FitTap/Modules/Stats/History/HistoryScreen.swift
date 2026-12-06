import DesignSystem
import NavigatorUI
import SwiftUI

/// History: the workouts of one month, opened from that month's card on
/// Stats.
struct HistoryScreen: View {
    @State private var screenModel: HistoryScreenModel
    @Environment(\.navigator) private var navigator

    /// - Parameter month: Any day in the month to show.
    init(month: Date) {
        _screenModel = State(initialValue: HistoryScreenModel(month: month))
    }

    var body: some View {
        HistoryView(
            month: screenModel.month,
            onTapWorkout: { screenModel.didTapWorkout(id: $0) },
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
