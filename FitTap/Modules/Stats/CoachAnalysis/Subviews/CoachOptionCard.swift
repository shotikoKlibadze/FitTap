import DesignSystem
import SwiftUI

/// One way forward on the coach's brief: its letter, name and target
/// ("Load jump · 27.5 kg /side × 6"), what it means, why pick it, and its
/// tags. The Custom card also has a button for each value the user sets.
///
/// With an `onTap` the whole card is a tap target with a radio on the
/// right, and the picked one gets an edge in the card's own colour: gold,
/// red, green or purple. Without one it is a card to read: no radio, no
/// tap.
struct CoachOptionCard: View {
    let item: CoachOptionItem
    let isSelected: Bool
    let onTap: (() -> Void)?
    /// Called with the value to change when one of the Custom card's
    /// buttons is tapped.
    var onTapField: (CoachOptionField.Kind) -> Void = { _ in }

    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        if let onTap {
            if item.fields.isEmpty {
                Button(action: onTap) { selectable }
                    .buttonStyle(.press)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
            } else {
                // Not a button: it has buttons of its own inside, and a
                // button inside a button doesn't take taps. Tapping the
                // card anywhere else still picks it.
                selectable
                    .onTapGesture(perform: onTap)
                    .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        } else {
            CoachOptionCardContent(item: item, isSelected: false, showsRadio: false, onTapField: onTapField)
                .elevatedSurface(in: shape)
        }
    }

    private var selectable: some View {
        CoachOptionCardContent(item: item, isSelected: isSelected, showsRadio: true, onTapField: onTapField)
            .elevatedSurface(in: shape)
            .overlay {
                shape.strokeBorder(item.accent.color, lineWidth: 1.5)
                    .opacity(isSelected ? 1 : 0)
            }
            .contentShape(shape)
            .animation(.smooth(duration: 0.25), value: isSelected)
    }
}

/// The card's inside, shared by its selectable and read-only forms.
private struct CoachOptionCardContent: View {
    let item: CoachOptionItem
    let isSelected: Bool
    let showsRadio: Bool
    let onTapField: (CoachOptionField.Kind) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .top, spacing: 10) {
                CoachOptionLetter(letter: item.letter, color: item.accent.color)
                VStack(alignment: .leading, spacing: 2) {
                    Text("\(Text(item.title).foregroundStyle(FTColors.textPrimary))\(Text(item.target.isEmpty ? "" : " · \(item.target)").foregroundStyle(item.accent.color))")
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
                    CoachOptionRadio(isSelected: isSelected, color: item.accent.color)
                }
            }
            if !item.detail.isEmpty {
                Text(item.detail)
                    .font(FTFonts.subheadline)
                    .foregroundStyle(FTColors.textSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    // New letters fade in while the text is written out.
                    .contentTransition(.opacity)
                    .transition(.opacity)
            }
            if !item.fields.isEmpty {
                HStack(spacing: 8) {
                    ForEach(item.fields) { field in
                        PillButton(title: field.title, style: .secondary, size: .compact) { onTapField(field.kind) }
                    }
                }
            }
            if !item.tags.isEmpty {
                HStack(spacing: 6) {
                    ForEach(item.tags) { tag in
                        CoachOptionTagView(tag: tag)
                    }
                }
                .transition(.opacity)
            }
        }
        .multilineTextAlignment(.leading)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
    }
}

private extension CoachOptionAccent {
    var color: Color {
        switch self {
        case .strength: FTColors.yellow
        case .risky: FTColors.redAccent
        case .muscle: FTColors.greenAccent
        case .custom: FTColors.purple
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

/// An empty ring, or a ring with a dot in the card's colour when picked.
private struct CoachOptionRadio: View {
    let isSelected: Bool
    let color: Color

    var body: some View {
        ZStack {
            Circle()
                .strokeBorder(isSelected ? color : FTColors.textSecondary, lineWidth: 2)
            if isSelected {
                Circle()
                    .fill(color)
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
                // The user's own numbers: purple, with a button per value.
                CoachOptionCard(
                    item: CoachOptionItem.customSample,
                    isSelected: selectedModelChoice == "D",
                    onTap: { selectedModelChoice = "D" },
                    onTapField: { _ in selectedModelChoice = "D" },
                )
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
