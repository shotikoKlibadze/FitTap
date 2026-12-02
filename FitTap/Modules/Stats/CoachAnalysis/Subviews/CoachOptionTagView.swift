import DesignSystem
import SwiftUI

/// A tag under an option card, in small caps on a tinted capsule.
struct CoachOptionTagView: View {
    let tag: CoachOptionTag

    var body: some View {
        Text(tag.title)
            .font(FTFonts.caption2Bold)
            .textCase(.uppercase)
            .kerning(0.6)
            .foregroundStyle(foreground)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(background))
    }

    private var foreground: Color {
        switch tag.style {
        case .recommended, .muscle: FTColors.greenAccent
        case .strength: FTColors.yellow
        case .risky: FTColors.redAccent
        }
    }

    private var background: Color {
        switch tag.style {
        case .recommended, .muscle: FTColors.surfaceSecondary
        case .strength: FTColors.yellowSurface
        case .risky: FTColors.redAccentSurface
        }
    }
}

#if DEBUG
private struct CoachOptionTagViewPreviewHost: View {
    var body: some View {
        HStack(spacing: 6) {
            CoachOptionTagView(tag: CoachOptionTag(title: "Recommended", style: .recommended))
            CoachOptionTagView(tag: CoachOptionTag(title: "Best for strength", style: .strength))
            CoachOptionTagView(tag: CoachOptionTag(title: "Aggressive", style: .risky))
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    CoachOptionTagViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    CoachOptionTagViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
