import SwiftUI

/// Full-width button that opens something the AI does for the user, such
/// as "Coach": a sparkle wand and a title in AI gold, on the AI-gold
/// surface, inside a gold border.
///
/// Gold is the colour of anything the app says or does on its own, so
/// this is the one button that isn't green, gray or red. It is a rounded
/// rectangle, not a pill, which sets it apart from the action pills and
/// lets it sit with the cards around it. It is as tall as a regular
/// `PillButton`.
public struct AIButton: View {
    let title: String
    let action: () -> Void

    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    private let size = PillButtonSize.regular
    private let shape = RoundedRectangle(cornerRadius: 16, style: .continuous)

    public var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                FTIcons.wandAndSparkles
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
    }
}

#if DEBUG
private struct AIButtonPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 16) {
            AIButton(title: "Coach") { taps += 1 }
            // Beside a regular pill, to compare height and weight.
            PillButton(title: "Save", style: .secondary) { taps += 1 }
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
