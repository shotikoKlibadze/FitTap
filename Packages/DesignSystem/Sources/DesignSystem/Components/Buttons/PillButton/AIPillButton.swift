import SwiftUI

/// Full-width pill that opens something the AI does for the user, such as
/// "Coach Analysis": a sparkle wand and a title in AI gold, on the AI-gold
/// surface, inside a gold ring.
///
/// Gold is the colour of anything the app says or does on its own, so
/// this is the one pill that isn't green, gray or red. It is drawn the
/// same way as the round `SuggestionButton` (gold glyph, gold surface,
/// gold ring) and is as tall as a regular `PillButton`, so the two sit
/// together.
public struct AIPillButton: View {
    let title: String
    let action: () -> Void

    public init(title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    private let size = PillButtonSize.regular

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
            .background(Capsule().fill(FTColors.aiGoldSurface))
            .overlay(Capsule().strokeBorder(FTColors.aiGold, lineWidth: 1.5))
            .contentShape(Capsule())
        }
        .buttonStyle(.press)
    }
}

#if DEBUG
private struct AIPillButtonPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 16) {
            AIPillButton(title: "Coach Analysis") { taps += 1 }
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
    AIPillButtonPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AIPillButtonPreviewHost()
        .preferredColorScheme(.light)
}
#endif
