import DesignSystem
import SwiftUI

/// The month's totals at the top of History: workouts done, time trained,
/// and workouts missed (in red when there are any).
struct HistorySummaryCard: View {
    let workoutCount: Int
    /// "11h 40m".
    let time: String
    let missedCount: Int

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            HistorySummaryFigure(label: "Workouts", value: "\(workoutCount)")
            HistorySummaryFigure(label: "Time", value: time)
            HistorySummaryFigure(
                label: "Missed",
                value: "\(missedCount)",
                color: missedCount > 0 ? FTColors.redAccent : FTColors.textPrimary,
            )
        }
        .padding(16)
        .elevatedSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

/// One total: a small capitalised label over a big number.
private struct HistorySummaryFigure: View {
    let label: String
    let value: String
    var color: Color = FTColors.textPrimary

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(FTFonts.caption2Semibold)
                .foregroundStyle(FTColors.textSecondary)
                .textCase(.uppercase)
                .kerning(0.8)
            Text(value)
                .font(FTFonts.title2Bold)
                .foregroundStyle(color)
                .monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
private struct HistorySummaryCardPreviewHost: View {
    @State private var missed = 1

    var body: some View {
        VStack(spacing: 16) {
            HistorySummaryCard(workoutCount: 14, time: "11h 40m", missedCount: missed)
            PillButton(title: missed > 0 ? "None missed" : "One missed", style: .secondary, size: .compact) {
                missed = missed > 0 ? 0 : 1
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    HistorySummaryCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    HistorySummaryCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
