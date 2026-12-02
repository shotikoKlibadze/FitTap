import DesignSystem
import SwiftUI

/// A week's dates on the left, its workout count on the right.
struct HistoryWeekHeader: View {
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
    }
}

#if DEBUG
private struct HistoryWeekHeaderPreviewHost: View {
    var body: some View {
        HistoryWeekHeader(title: "Oct 27 – Nov 2", count: "3 workouts")
            .padding(16)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    HistoryWeekHeaderPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    HistoryWeekHeaderPreviewHost()
        .preferredColorScheme(.light)
}
#endif
