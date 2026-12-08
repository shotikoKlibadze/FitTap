import SwiftUI

/// A bare text action — "See All" beside a section title, a quiet link at
/// the end of a card, "Leave as is" under a main button. Text with nothing
/// around it; a press dims it. The whole label is tappable, with a little
/// room past the glyphs so a thumb lands.
public struct TextButton: View {
    /// What the action is, which decides its colour.
    public enum Style {
        /// Goes somewhere or shows more: green. The usual one.
        case accent
        /// Steps back without doing anything, under a main action: a
        /// held-back yellow, so it is there but doesn't compete.
        case quiet
    }

    let title: String
    let style: Style
    let action: () -> Void

    public init(title: String, style: Style = .accent, action: @escaping () -> Void) {
        self.title = title
        self.style = style
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Text(title)
                .font(FTFonts.subheadlineSemibold)
                .foregroundStyle(color)
                .padding(.vertical, 6)
                .padding(.horizontal, 4)
                .contentShape(Rectangle())
        }
        .buttonStyle(.press)
    }

    private var color: Color {
        switch style {
        case .accent: FTColors.greenAccent
        case .quiet: FTColors.yellowQuiet
        }
    }
}

#if DEBUG
private struct TextButtonPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                SectionHeader(title: "Progression")
                Spacer()
                TextButton(title: "See All") { taps += 1 }
            }
            TextButton(title: "Show more") { taps += 1 }
            TextButton(title: "Leave as is", style: .quiet) { taps += 1 }
            Text("\(taps) taps")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    TextButtonPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    TextButtonPreviewHost()
        .preferredColorScheme(.light)
}
#endif
