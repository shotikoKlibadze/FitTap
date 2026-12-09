import SwiftUI

/// Full-width button that opens something the AI does for the user, such
/// as "Coach": the Apple Intelligence mark and a title in AI gold, on the
/// AI-gold surface, inside a gold border.
///
/// Gold is the colour of anything the app says or does on its own, so
/// this is the one button that isn't green, gray or red. It is a rounded
/// rectangle, not a pill, which sets it apart from the action pills and
/// lets it sit with the cards around it. It is as tall as a regular
/// `PillButton`.
///
/// When `isAvailable` is false the mark is the crossed-out one, telling
/// the user before they tap that the AI can't answer right now. The button
/// still works: what it opens decides what to show without the AI.
public struct AIButton: View {
    let title: String
    let isAvailable: Bool
    let action: () -> Void

    public init(title: String, isAvailable: Bool = true, action: @escaping () -> Void) {
        self.title = title
        self.isAvailable = isAvailable
        self.action = action
    }

    private let size = PillButtonSize.regular
    private let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                (isAvailable ? FTIcons.appleIntelligence : FTIcons.appleIntelligenceUnavailable)
                    .contentTransition(.symbolEffect(.replace))
                Text(title)
            }
            .font(size.font)
            .foregroundStyle(FTColors.aiGold)
            .frame(maxWidth: .infinity)
            .frame(height: size.height)
            .background(shape.fill(FTColors.aiGoldSurface))
            .overlay(shape.strokeBorder(FTColors.aiGold, lineWidth: 1.5))
            .contentShape(shape)
        }
        .buttonStyle(.press)
        .accessibilityLabel(isAvailable ? title : "\(title), AI not available")
    }
}

#if DEBUG
private struct AIButtonPreviewHost: View {
    @State private var taps = 0
    @State private var isAvailable = true

    var body: some View {
        VStack(spacing: 16) {
            AIButton(title: "Coach", isAvailable: isAvailable) { taps += 1 }
            // Beside a regular pill, to compare height and weight.
            PillButton(title: isAvailable ? "Make the AI unavailable" : "Make the AI available", style: .secondary) {
                isAvailable.toggle()
            }
            Text("\(taps) taps")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    AIButtonPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AIButtonPreviewHost()
        .preferredColorScheme(.light)
}
#endif
