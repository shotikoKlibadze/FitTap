import DesignSystem
import SwiftUI

/// One cardio session as its own card: a coloured rail (green for a run,
/// blue otherwise), the headline big — a run's distance, else its time —
/// with the exercise and day under it, and a run's time on the right.
/// Tapping it opens the workout.
struct CardioSessionRow: View {
    let item: CardioSessionItem
    let onTap: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Capsule()
                    .fill(item.isRun ? FTColors.greenAccent : FTColors.blue)
                    .frame(width: 3, height: 40)
                VStack(alignment: .leading, spacing: 2) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(item.headline)
                            .font(FTFonts.title2Bold)
                            .foregroundStyle(FTColors.textPrimary)
                        Text(item.headlineUnit)
                            .font(FTFonts.footnote)
                            .foregroundStyle(FTColors.textSecondary)
                    }
                    Text(item.subtitle)
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                }
                .lineLimit(1)
                Spacer(minLength: 8)
                if let time = item.time {
                    VStack(alignment: .trailing, spacing: 1) {
                        Text(time)
                            .font(FTFonts.subheadlineSemibold)
                            .foregroundStyle(FTColors.textPrimary)
                        Text("time")
                            .font(FTFonts.caption2)
                            .foregroundStyle(FTColors.textSecondary)
                    }
                }
            }
            .monospacedDigit()
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity, minHeight: 64)
            .elevatedSurface(in: shape)
            .contentShape(shape)
        }
        .buttonStyle(.press)
    }
}

#if DEBUG
private struct CardioSessionRowPreviewHost: View {
    /// Tap a card to count the taps.
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 10) {
            ForEach(CardioSessionItem.samples) { item in
                CardioSessionRow(item: item) { taps += 1 }
            }
            Text("Taps: \(taps)")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    CardioSessionRowPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    CardioSessionRowPreviewHost()
        .preferredColorScheme(.light)
}
#endif
