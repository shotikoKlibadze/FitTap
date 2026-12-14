import DesignSystem
import SwiftUI

/// The new bests of a finished workout in one card, a thin line between
/// rows, as the exercises are listed. Each row: the exercise with what got
/// better under it, and the new best set in gold on the right.
struct NewBestList: View {
    let items: [NewBestItem]

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                if index > 0 {
                    Rectangle()
                        .fill(FTColors.divider)
                        .frame(height: 1)
                        .padding(.leading, 16)
                }
                NewBestListRow(item: item)
            }
        }
        .elevatedSurface(in: shape, elevation: .compact)
    }
}

/// One new best.
private struct NewBestListRow: View {
    let item: NewBestItem

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(item.exerciseName)
                    .font(FTFonts.headline)
                    .foregroundStyle(FTColors.textPrimary)
                    .lineLimit(1)
                Text(item.improvement)
                    .font(FTFonts.footnote)
                    .foregroundStyle(FTColors.textSecondary)
                    .monospacedDigit()
                    .lineLimit(1)
            }
            Spacer(minLength: 8)
            Text(item.now)
                .font(FTFonts.bodySemibold)
                .foregroundStyle(FTColors.yellow)
                .monospacedDigit()
                .lineLimit(1)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
private struct NewBestListPreviewHost: View {
    /// Tap to drop the last best, as a workout with one would show.
    @State private var count = NewBestItem.samples.count

    var body: some View {
        NewBestList(items: Array(NewBestItem.samples.prefix(count)))
            .onTapGesture { count = count > 1 ? count - 1 : NewBestItem.samples.count }
            .padding(16)
            .frame(maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    NewBestListPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    NewBestListPreviewHost()
        .preferredColorScheme(.light)
}
#endif
