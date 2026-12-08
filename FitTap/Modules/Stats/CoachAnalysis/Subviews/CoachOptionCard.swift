import DesignSystem
import SwiftUI

/// One way forward on the coach's brief: its letter, name and target
/// ("Load jump · 27.5 kg /side × 6"), what it means, why pick it, and its
/// tags.
///
/// With an `onTap` the whole card is a tap target with a radio on the
/// right, and the picked one gets a gold edge. Without one it is a card to
/// read: no radio, no tap.
struct CoachOptionCard: View {
    let item: CoachOptionItem
    let isSelected: Bool
    let onTap: (() -> Void)?

    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        if let onTap {
            Button(action: onTap) {
                CoachOptionCardContent(item: item, isSelected: isSelected, showsRadio: true)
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
        } else {
            CoachOptionCardContent(item: item, isSelected: false, showsRadio: false)
                .elevatedSurface(in: shape)
        }
    }
}

/// The card's inside, shared by its selectable and read-only forms.
private struct CoachOptionCardContent: View {
    let item: CoachOptionItem
    let isSelected: Bool
    let showsRadio: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                CoachOptionLetter(letter: item.letter, color: accent)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(Text(item.title).foregroundStyle(FTColors.textPrimary))\(Text(item.target.isEmpty ? "" : " · \(item.target)").foregroundStyle(accent))")
                        .font(FTFonts.headline)
                        .monospacedDigit()
                    if let subtitle = item.subtitle {
                        Text(subtitle)
                            .font(FTFonts.footnote)
                            .foregroundStyle(FTColors.textSecondary)
                    }
                }
                Spacer(minLength: 8)
                if showsRadio {
                    CoachOptionRadio(isSelected: isSelected)
                }
            }
            if !item.detail.isEmpty {
                Text(item.detail)
                    .font(FTFonts.subheadline)
                    .foregroundStyle(FTColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if !item.tags.isEmpty {
                HStack(spacing: 6) {
                    ForEach(item.tags) { tag in
                        CoachOptionTagView(tag: tag)
                    }
                }
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
    }

    private var accent: Color {
        switch item.accent {
        case .strength: FTColors.yellow
        case .risky: FTColors.redAccent
        case .muscle: FTColors.greenAccent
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
    @State private var selected = "A"
    @State private var selectedModelChoice = "A"

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                // Swift's options, with the line under the title.
                ForEach(CoachOptionItem.samples) { item in
                    CoachOptionCard(item: item, isSelected: item.id == selected) { selected = item.id }
                }
                // The model's choices, without it.
                ForEach(CoachOptionItem.modelSamples) { item in
                    CoachOptionCard(item: item, isSelected: item.id == selectedModelChoice) { selectedModelChoice = item.id }
                }
                // Read-only: no radio, no tap.
                CoachOptionCard(item: CoachOptionItem.modelSamples[2], isSelected: false, onTap: nil)
            }
        }
        .contentMargins(16, for: .scrollContent)
        .scrollIndicators(.hidden)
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
