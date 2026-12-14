import DesignSystem
import SwiftUI

/// One cardio session on the Cardio screen: the exercise, the day and a
/// run's distance below it, and how long it took on the right. Tapping it
/// opens the workout.
struct CardioSessionRow: View {
    let item: CardioSessionItem
    let onTap: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(item.name)
                        .font(FTFonts.headline)
                        .foregroundStyle(FTColors.textPrimary)
                        .lineLimit(1)
                    Text(item.detail)
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                        .monospacedDigit()
                        .lineLimit(1)
                }
                Spacer(minLength: 8)
                Text(item.total)
                    .font(FTFonts.headlineBold)
                    .foregroundStyle(FTColors.textPrimary)
                    .monospacedDigit()
            }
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
    /// Tap a row to count the taps.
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
