import DesignSystem
import SwiftUI

/// One month of workouts: the totals card, then each week with its dates
/// and count over its workouts, newest first. The month's name is in the
/// toolbar.
struct HistoryView: View {
    /// Nil before the first load: an empty screen.
    let month: HistoryMonth?
    let onTapWorkout: (UUID) -> Void

    var body: some View {
        ScrollView {
            if let month {
                LazyVStack(alignment: .leading, spacing: 10) {
                    HistorySummaryCard(workoutCount: month.workoutCount, time: month.time, missedCount: month.missedCount)
                        .padding(.bottom, 8)
                    if month.weeks.isEmpty {
                        Text("Nothing logged this month.")
                            .font(FTFonts.body)
                            .foregroundStyle(FTColors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.top, 24)
                    }
                    ForEach(month.weeks) { week in
                        HistoryWeekHeader(title: week.title, count: week.count)
                            .padding(.top, 8)
                        ForEach(week.workouts) { item in
                            HistoryWorkoutRow(item: item) { onTapWorkout(item.id) }
                        }
                    }
                }
            }
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        .background(FTColors.background)
    }
}

#if DEBUG
private struct HistoryViewPreviewHost: View {
    @State private var lastTapped: UUID?

    var body: some View {
        HistoryView(month: HistoryMonth.sample) { lastTapped = $0 }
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
