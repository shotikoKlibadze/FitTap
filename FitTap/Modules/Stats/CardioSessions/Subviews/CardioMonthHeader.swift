import DesignSystem
import SwiftUI

/// A month's heading on the Cardio screen: its name on the left, how many
/// sessions and how far on the right.
struct CardioMonthHeader: View {
    let title: String
    let summary: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(title)
                .font(FTFonts.headline)
                .foregroundStyle(FTColors.textPrimary)
            Spacer(minLength: 8)
            Text(summary)
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
                .monospacedDigit()
        }
        .lineLimit(1)
        .padding(.horizontal, 4)
    }
}

#if DEBUG
private struct CardioMonthHeaderPreviewHost: View {
    @State private var isLong = false

    var body: some View {
        CardioMonthHeader(
            title: isLong ? "September 2025" : "October",
            summary: isLong ? "12 sessions · 101.4 km" : "8 sessions · 43.3 km",
        )
        .onTapGesture { isLong.toggle() }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    CardioMonthHeaderPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    CardioMonthHeaderPreviewHost()
        .preferredColorScheme(.light)
}
#endif
