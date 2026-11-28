import DesignSystem
import NavigatorUI
import SwiftUI

/// History: the workouts of one month at a time, swiped sideways between
/// months, opened from the History card on Stats.
struct HistoryScreen: View {
    @State private var screenModel: HistoryScreenModel
    @Environment(\.navigator) private var navigator

    /// - Parameter month: Any day in the month to open on.
    init(month: Date) {
        _screenModel = State(initialValue: HistoryScreenModel(month: month))
    }

    var body: some View {
        HistoryView(
            months: screenModel.months,
            selectedMonth: $screenModel.selectedMonth,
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
        if navigator.dismiss() { return }
        navigator.pop()
    }
}
