import DesignSystem
import SwiftUI

/// The exercise's recent sessions as a bar chart on a card of its own,
/// titled "Progression" with the legend on the right: how tall a bar is
/// says how heavy the session was, its colour whether it went clean. The personal best lives in its
/// own card above, so no bar is singled out for it.
struct ProgressChartCard: View {
    let bars: [SessionBar]

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Text("Progression")
                    .font(FTFonts.headline)
                    .foregroundStyle(FTColors.textPrimary)
                Spacer(minLength: 8)
                SessionBarLegend()
            }
            SessionBarChart(bars: bars)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .elevatedSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

#if DEBUG
private struct ProgressChartCardPreviewHost: View {
    /// Tap the card to step through 1, 3, 7 and 14 sessions.
    @State private var step = 3

    private let counts = [1, 3, 7, 14]

    var body: some View {
        ProgressChartCard(bars: Array(SessionBar.samples.suffix(counts[step % counts.count])))
            .contentShape(Rectangle())
            .onTapGesture { step += 1 }
            .padding(16)
            .frame(maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    ProgressChartCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ProgressChartCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
