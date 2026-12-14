import DesignSystem
import SwiftUI

/// A run's speed in three tiles side by side: average, top and pace. The
/// highlighted one's number is in the speed colour.
struct RunSpeedTiles: View {
    let speeds: [RunDetailsItem.Speed]

    var body: some View {
        HStack(spacing: 10) {
            ForEach(speeds) { speed in
                RunSpeedTile(speed: speed)
            }
        }
    }
}

/// One tile.
private struct RunSpeedTile: View {
    let speed: RunDetailsItem.Speed

    private let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(speed.title)
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
                .lineLimit(1)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(speed.value)
                    .font(FTFonts.title3Bold)
                    .foregroundStyle(speed.isHighlighted ? FTColors.blue : FTColors.textPrimary)
                Text(speed.unit)
                    .font(FTFonts.caption)
                    .foregroundStyle(FTColors.textSecondary)
            }
            .monospacedDigit()
            .lineLimit(1)
            .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .elevatedSurface(in: shape, elevation: .compact)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
private struct RunSpeedTilesPreviewHost: View {
    /// Tap to drop the pace tile.
    @State private var count = RunDetailsItem.sample.speeds.count

    var body: some View {
        RunSpeedTiles(speeds: Array(RunDetailsItem.sample.speeds.prefix(count)))
            .onTapGesture { count = count > 1 ? count - 1 : RunDetailsItem.sample.speeds.count }
            .padding(16)
            .frame(maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    RunSpeedTilesPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    RunSpeedTilesPreviewHost()
        .preferredColorScheme(.light)
}
#endif
