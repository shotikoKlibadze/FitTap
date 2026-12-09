import SwiftUI

/// Full-width pill button with a flat fill — for actions inside sheets,
/// alerts and cards, where glass would sit on glass. On the screen itself,
/// over scrolling content, use `GlassPillButton`. A new look is a new
/// `PillStyle` case, never a restyled copy of this button.
///
/// While `isLoading` is true the title gives way to a spinner in the
/// title's colour and taps are ignored: the action is under way. The pill
/// keeps its size and fill, so nothing around it moves.
public struct PillButton: View {
    let title: String
    let style: PillStyle
    let size: PillButtonSize
    let disabled: Bool
    let isLoading: Bool
    let action: () -> Void

    public init(
        title: String,
        style: PillStyle = .primary,
        size: PillButtonSize = .regular,
        disabled: Bool = false,
        isLoading: Bool = false,
        action: @escaping () -> Void,
    ) {
        self.title = title
        self.style = style
        self.size = size
        self.disabled = disabled
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ZStack {
                if isLoading {
                    ProgressView()
                        .tint(style.text)
                        .transition(.opacity)
                } else {
                    Text(title)
                        .font(size.font)
                        .foregroundStyle(disabled ? FTColors.textSecondary : style.text)
                        .transition(.opacity)
                }
            }
                .frame(maxWidth: .infinity)
                .frame(height: size.height)
                // Disabled, every style falls back to the quiet surface.
                .background(Capsule().fill(disabled ? FTColors.surfaceSecondary : style.fill))
                .contentShape(Capsule())
        }
        .buttonStyle(.press)
        .disabled(disabled)
        .allowsHitTesting(!isLoading)
        .animation(.smooth(duration: 0.2), value: isLoading)
        .accessibilityLabel(isLoading ? "\(title), in progress" : title)
    }
}

#if DEBUG
private struct PillButtonPreviewHost: View {
    @State private var tapCount = 0
    @State private var isDisabled = false
    @State private var isLoading = false

    var body: some View {
        VStack(spacing: 16) {
            Text("Taps: \(tapCount)")
                .font(FTFonts.body)
                .foregroundStyle(FTColors.textSecondary)
            PillButton(title: "Save", disabled: isDisabled, isLoading: isLoading) { tapCount += 1 }
            PillButton(title: "Cancel", style: .secondary, disabled: isDisabled) { tapCount += 1 }
            PillButton(title: "Discard", style: .destructive, disabled: isDisabled) { tapCount += 1 }
            PillButton(title: "+ Add Set", style: .add, size: .compact, disabled: isDisabled) { tapCount += 1 }
            PillButton(title: isDisabled ? "Enable them" : "Disable them", style: .secondary) { isDisabled.toggle() }
            PillButton(title: isLoading ? "Stop Save loading" : "Make Save load", style: .secondary) { isLoading.toggle() }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.surface)
    }
}

#Preview("Dark") {
    PillButtonPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    PillButtonPreviewHost()
        .preferredColorScheme(.light)
}
#endif
