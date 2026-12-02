import DesignSystem
import SwiftUI

/// One way forward on the coach's brief: its letter, name and target
/// ("Load jump · 27.5 kg /side × 6"), what it means, why pick it, and its
/// tags. The whole card is the tap target; the picked one gets a gold edge
/// and a filled radio.
struct CoachOptionCard: View {
    let item: CoachOptionItem
    let isSelected: Bool
    let onTap: () -> Void

    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        Button(action: onTap) {
            VStack(alignment: .leading, spacing: 10) {
                HStack(alignment: .top, spacing: 10) {
                    CoachOptionLetter(letter: item.letter, color: accent)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(Text(item.title).foregroundStyle(FTColors.textPrimary))\(Text(" · \(item.target)").foregroundStyle(accent))")
                            .font(FTFonts.headline)
                            .monospacedDigit()
                        Text(item.subtitle)
                            .font(FTFonts.footnote)
                            .foregroundStyle(FTColors.textSecondary)
                    }
                    Spacer(minLength: 8)
                    CoachOptionRadio(isSelected: isSelected)
                }
                Text(item.detail)
                    .font(FTFonts.subheadline)
                    .foregroundStyle(FTColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                HStack(spacing: 6) {
                    ForEach(item.tags) { tag in
                        CoachOptionTagView(tag: tag)
                    }
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .elevatedSurface(in: shape)
            .overlay {
                shape.strokeBorder(FTColors.yellow, lineWidth: 1.5)
                    .opacity(isSelected ? 1 : 0)
            }
            .contentShape(shape)
        }
        .buttonStyle(.press)
        .animation(.smooth(duration: 0.25), value: isSelected)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    /// A is gold, B red, C green, as in the coach's colours for strength,
    /// risk and muscle.
    private var accent: Color {
        switch item.id {
        case .loadJump: FTColors.yellow
        case .holdReps: FTColors.redAccent
        case .repClimb: FTColors.greenAccent
        }
    }
}

/// The option's letter in a ring of its colour.
private struct CoachOptionLetter: View {
    let letter: String
    let color: Color

    var body: some View {
        Text(letter)
            .font(FTFonts.captionBold)
            .foregroundStyle(color)
            .frame(width: 26, height: 26)
            .overlay(Circle().strokeBorder(color, lineWidth: 1.5))
    }
}

/// An empty ring, or a gold ring with a dot when picked.
private struct CoachOptionRadio: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? FTColors.yellow : FTColors.textSecondary, lineWidth: 2)
            if isSelected {
                Circle()
                    .fill(FTColors.yellow)
                    .padding(6)
            }
        }
        .frame(width: 24, height: 24)
    }
}

#if DEBUG
private struct CoachOptionCardPreviewHost: View {
    @State private var selected: ProgressionOptionKind = .loadJump

    var body: some View {
        VStack(spacing: 12) {
            ForEach(CoachOptionItem.samples) { item in
                CoachOptionCard(item: item, isSelected: item.id == selected) { selected = item.id }
            }
        }
        .padding(16)
        .frame(maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    CoachOptionCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    CoachOptionCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
