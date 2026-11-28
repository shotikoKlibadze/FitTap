import DesignSystem
import SwiftUI

/// One month of History, scrolling on its own: the totals card, then each
/// week with its dates and count over its workouts, newest first.
struct HistoryMonthPage: View {
    let month: HistoryMonth
    let onTapWorkout: (UUID) -> Void

    var body: some View {
        ScrollView {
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
        // 8 + the scroll view's own 8 = the 16 pt gutter.
        .contentMargins(.horizontal, 8, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
    }
}

/// A week's dates on the left, its workout count on the right.
private struct HistoryWeekHeader: View {
    let title: String
    let count: String

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .font(FTFonts.subheadlineSemibold)
                .foregroundStyle(FTColors.textSecondary)
            Spacer(minLength: 8)
            Text(count)
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
                .monospacedDigit()
        }
        .padding(.horizontal, 4)
    }
}

#if DEBUG
private struct HistoryMonthPagePreviewHost: View {
    @State private var lastTapped: UUID?

    var body: some View {
        HistoryMonthPage(month: HistoryMonth.samples[1]) { lastTapped = $0 }
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    HistoryMonthPagePreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    HistoryMonthPagePreviewHost()
        .preferredColorScheme(.light)
}
#endif
