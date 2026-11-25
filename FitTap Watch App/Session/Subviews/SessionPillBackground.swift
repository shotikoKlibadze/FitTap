import SwiftUI

/// The fill behind a row of the session: the workout's own colour, strong
/// on the left and fading out to the right. A checked row keeps a little
/// more colour at its right end than an unchecked one.
struct SessionPillBackground: View {
    /// The workout's colour.
    let color: Color
    let isChecked: Bool

    /// How much of the colour shows at the left end, and at the right end
    /// of a checked and an unchecked row.
    private let leading = 0.30
    private let trailingChecked = 0.08
    private let trailingUnchecked = 0.04

    var body: some View {
        Capsule()
            .fill(LinearGradient(
                colors: [color.opacity(leading), color.opacity(isChecked ? trailingChecked : trailingUnchecked)],
                startPoint: .leading,
                endPoint: .trailing,
            ))
            .animation(.smooth(duration: 0.2), value: isChecked)
    }
}

#if DEBUG
private struct SessionPillBackgroundPreviewHost: View {
    @State private var isChecked = false

    var body: some View {
        // Tap to check and uncheck.
        SessionPillBackground(color: .pink, isChecked: isChecked)
            .frame(height: 40)
            .contentShape(Capsule())
            .onTapGesture { isChecked.toggle() }
    }
}

#Preview("Dark") {
    SessionPillBackgroundPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionPillBackgroundPreviewHost()
        .preferredColorScheme(.light)
}
#endif
