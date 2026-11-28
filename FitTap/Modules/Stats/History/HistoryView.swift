import DesignSystem
import SwiftUI

/// Workouts month by month: one page per month, oldest first, swiped
/// sideways. Each page shows the month's totals and its weeks of workouts.
/// The month's name is in the toolbar.
struct HistoryView: View {
    /// Oldest first.
    let months: [HistoryMonth]
    /// The month on screen, by its first day.
    @Binding var selectedMonth: Date
    let onTapWorkout: (UUID) -> Void

    var body: some View {
        TabView(selection: $selectedMonth) {
            ForEach(months) { month in
                HistoryMonthPage(month: month, onTapWorkout: onTapWorkout)
                    .tag(month.id)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .background(FTColors.background)
    }
}

#if DEBUG
private struct HistoryViewPreviewHost: View {
    @State private var selectedMonth = HistoryMonth.samples[1].id
    @State private var lastTapped: UUID?

    var body: some View {
        HistoryView(months: HistoryMonth.samples, selectedMonth: $selectedMonth) { lastTapped = $0 }
    }
}

#Preview("Dark") {
    HistoryViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    HistoryViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
