import DesignSystem
import SwiftUI

/// One exercise on the full progression grid, as a tile half the screen
/// wide: its name and trend arrow on top, its latest best set underneath —
/// the number large, the unit small beside it. A rising exercise gets a
/// faint green wash from the top corner, so progress shows at a glance.
struct ProgressionTile: View {
    let item: StatsProgressionItem
    let action: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Text(item.title)
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                        .lineLimit(1)
                    Spacer(minLength: 0)
                    ProgressionTileTrendArrow(trend: item.trend)
                }
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    Text(item.number)
                        .font(FTFonts.title2Bold)
                        .foregroundStyle(FTColors.textPrimary)
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                    Text(item.unit)
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 12)
            .padding(.vertical, 12)
            .background { risingWash }
            .contentShape(shape)
        }
        .buttonStyle(.press)
        // Clip the press highlight and the wash to the corners; the surface
        // and its shadow sit under the clip.
        .clipShape(shape)
        .elevatedSurface(in: shape, elevation: .compact)
    }

    /// The green wash on a rising tile: strongest at the top-leading corner,
    /// gone by the middle. No `FTColors` token is a tint wash, so it is
    /// `greenAccent` at low opacity, as `redAccentSurface` is for red.
    @ViewBuilder
    private var risingWash: some View {
        if item.trend == .up {
            LinearGradient(
                colors: [FTColors.greenAccent.opacity(0.18), FTColors.greenAccent.opacity(0)],
                startPoint: .topLeading,
                endPoint: .center,
            )
        }
    }
}

/// The trend arrow in a tile's top corner: green up, grey flat, red down.
private struct ProgressionTileTrendArrow: View {
    let trend: ProgressionListItem.Trend

    var body: some View {
        Group {
            switch trend {
            case .up: FTIcons.arrowUp.foregroundStyle(FTColors.greenAccent)
            case .flat: FTIcons.arrowRight.foregroundStyle(FTColors.textSecondary)
            case .down: FTIcons.arrowDown.foregroundStyle(FTColors.redAccent)
            }
        }
        .font(FTFonts.footnoteSemibold)
    }
}

#if DEBUG
private struct ProgressionTilePreviewHost: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 16) {
            LazyVGrid(columns: [GridItem(.flexible(), spacing: 10), GridItem(.flexible())], spacing: 10) {
                ForEach(StatsProgressionItem.samples) { item in
                    ProgressionTile(item: item) { taps += 1 }
                }
            }
            Text("\(taps) taps")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
        }
        .padding(16)
        .frame(maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    ProgressionTilePreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ProgressionTilePreviewHost()
        .preferredColorScheme(.light)
}
#endif
