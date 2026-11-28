import DesignSystem
import SwiftUI

/// One new best on a finished workout: the "New best" tag and the
/// exercise, the old best and the new one side by side, and the coach's
/// note under them. Until the note starts arriving, two faint lines hold
/// its place.
struct NewBestCard: View {
    let item: NewBestItem

    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                NewBestTag()
                Text(item.exerciseName)
                    .font(FTFonts.headline)
                    .foregroundStyle(FTColors.textPrimary)
                    .lineLimit(1)
            }
            HStack(alignment: .firstTextBaseline, spacing: 8) {
                Text(item.previous)
                    .font(FTFonts.subheadline)
                    .foregroundStyle(FTColors.textSecondary)
                FTIcons.arrowRight
                    .font(FTFonts.caption)
                    .foregroundStyle(FTColors.textSecondary)
                Text(item.now)
                    .font(FTFonts.title3Bold)
                    .foregroundStyle(FTColors.yellow)
            }
            .monospacedDigit()
            if item.note.isEmpty {
                NewBestNotePlaceholder()
                    .transition(.opacity)
            } else {
                Text(item.note)
                    .font(FTFonts.subheadline)
                    .foregroundStyle(FTColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .elevatedSurface(in: shape)
        .animation(.smooth(duration: 0.3), value: item.note.isEmpty)
    }
}

/// Two faint bars where the note will be.
private struct NewBestNotePlaceholder: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Capsule()
                .fill(FTColors.textSecondaryPlaceholder)
                .frame(height: 10)
            Capsule()
                .fill(FTColors.textSecondaryPlaceholder)
                .frame(width: 160, height: 10)
        }
        .padding(.vertical, 3)
        .accessibilityLabel("The coach is writing")
    }
}

#if DEBUG
private struct NewBestCardPreviewHost: View {
    @State private var items = NewBestItem.samples

    var body: some View {
        VStack(spacing: 12) {
            ForEach(items) { item in
                NewBestCard(item: item)
            }
            PillButton(title: "Finish writing", style: .secondary, size: .compact) {
                items[1].note = "Two more reps than ever at 25 kg, after that best had stood for 2 weeks."
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    NewBestCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    NewBestCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
