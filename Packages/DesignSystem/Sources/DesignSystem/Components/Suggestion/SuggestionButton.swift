import SwiftUI

/// Round button that opens an exercise's progress and the coach's
/// suggestion — "time to add weight", "drop the weight, raise the reps".
/// AI-gold bar chart and ring on the AI-gold surface.
public struct SuggestionButton: View {
    let action: () -> Void

    public init(action: @escaping () -> Void) {
        self.action = action
    }

    public static let size: CGFloat = 32

    public var body: some View {
        Button(action: action) {
            FTIcons.chartBar
                .font(FTFonts.footnoteSemibold)
                .foregroundStyle(FTColors.aiGold)
                .frame(width: Self.size, height: Self.size)
                .background(Circle().fill(FTColors.aiGoldSurface))
                .overlay(Circle().strokeBorder(FTColors.aiGold, lineWidth: 1.5))
                .contentShape(Circle())
        }
        .buttonStyle(.press)
    }
}

#if DEBUG
private struct SuggestionButtonPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 16) {
            Text("Taps: \(taps)")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
            SuggestionButton { taps += 1 }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.surface)
    }
}

#Preview("Dark") {
    SuggestionButtonPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SuggestionButtonPreviewHost()
        .preferredColorScheme(.light)
}
#endif
