import DesignSystem
import SwiftUI

/// One session of an exercise as its own small card: a coloured rail on the
/// left for how it felt — green easy, yellow medium, red hard — then the
/// day, the top set's weight and sets × reps. A session with a failed set
/// always gets the red rail and "Failed a set" under the day. Unrated with
/// nothing failed: a plain grey rail.
struct SessionCard: View {
    let item: ExerciseSessionItem

    private let shape = RoundedRectangle(cornerRadius: 18, style: .continuous)

    var body: some View {
        HStack(spacing: 12) {
            Capsule()
                .fill(railColor)
                .frame(width: 3, height: 28)
            VStack(alignment: .leading, spacing: 2) {
                Text(item.title)
                    .font(FTFonts.body)
                    .foregroundStyle(FTColors.textPrimary)
                if item.failed {
                    Text("Failed a set")
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                }
            }
            .lineLimit(1)
            Spacer(minLength: 8)
            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(item.value)
                    .font(FTFonts.bodySemibold)
                    .foregroundStyle(FTColors.textPrimary)
                if let suffix = item.valueSuffix {
                    Text(suffix)
                        .font(FTFonts.body)
                        .foregroundStyle(FTColors.textSecondary)
                }
            }
            .monospacedDigit()
            .lineLimit(1)
            Text(item.sets)
                .font(FTFonts.subheadline)
                .foregroundStyle(FTColors.textSecondary)
                .monospacedDigit()
                .lineLimit(1)
                .padding(.leading, 8)
        }
        .padding(.horizontal, 14)
        .frame(minHeight: 62)
        .elevatedSurface(in: shape, elevation: .compact)
    }

    private var railColor: Color {
        if item.failed { return Effort.hard.color }
        return item.effort?.color ?? FTColors.separator
    }
}

#if DEBUG
private struct SessionCardPreviewHost: View {
    var body: some View {
        VStack(spacing: 8) {
            ForEach(ExerciseSessionItem.samples.prefix(5)) { item in
                SessionCard(item: item)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    SessionCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
