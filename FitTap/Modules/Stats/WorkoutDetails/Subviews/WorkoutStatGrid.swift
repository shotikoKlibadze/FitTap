import DesignSystem
import SwiftUI

/// The finished workout's numbers as tiles, two to a row: a short title,
/// then the number large with what it counts beside it. A tinted tile gets
/// a faint wash from its top corner.
struct WorkoutStatGrid: View {
    let tiles: [WorkoutStatTile]
    /// The workout's colour, for the `.workout` tint.
    let color: Color

    private let columns = [GridItem(.flexible(), spacing: 10), GridItem(.flexible(), spacing: 10)]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 10) {
            ForEach(tiles) { tile in
                WorkoutStatTileView(tile: tile, color: color)
            }
        }
    }
}

/// One tile.
private struct WorkoutStatTileView: View {
    let tile: WorkoutStatTile
    let color: Color

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(tile.title)
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
                .lineLimit(1)
            HStack(alignment: .firstTextBaseline, spacing: 5) {
                Text(tile.value)
                    .font(FTFonts.largeTitleBold)
                    .foregroundStyle(tile.tint == .best ? FTColors.yellow : FTColors.textPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(tile.unit)
                    .font(FTFonts.footnote)
                    .foregroundStyle(FTColors.textSecondary)
                    .lineLimit(1)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background { wash }
        .clipShape(shape)
        .elevatedSurface(in: shape, elevation: .compact)
        .accessibilityElement(children: .combine)
    }

    /// Strongest at the top-leading corner, gone by the middle. No
    /// `FTColors` token is a tint wash, so it is the colour at low opacity.
    @ViewBuilder
    private var wash: some View {
        if let washColor {
            LinearGradient(
                colors: [washColor.opacity(0.18), washColor.opacity(0)],
                startPoint: .topLeading,
                endPoint: .center,
            )
        }
    }

    private var washColor: Color? {
        switch tile.tint {
        case .none: nil
        case .workout: color
        case .best: FTColors.yellow
        }
    }
}

#if DEBUG
private struct WorkoutStatGridPreviewHost: View {
    /// Tap to drop the last tile, as a run shows fewer numbers.
    @State private var count = WorkoutStatTile.samples.count

    var body: some View {
        WorkoutStatGrid(tiles: Array(WorkoutStatTile.samples.prefix(count)), color: .pink)
            .onTapGesture { count = count > 1 ? count - 1 : WorkoutStatTile.samples.count }
            .padding(16)
            .frame(maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    WorkoutStatGridPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutStatGridPreviewHost()
        .preferredColorScheme(.light)
}
#endif
