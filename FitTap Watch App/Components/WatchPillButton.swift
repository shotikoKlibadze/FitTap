import DesignFonts
import SwiftUI

/// The Watch's full-width capsule button: green for the main action, red
/// words on the quiet surface for leaving or deleting.
struct WatchPillButton: View {
    enum Style {
        /// The main action: a green fill.
        case primary
        /// Leaving or deleting: red words on the card surface.
        case destructive
    }

    let title: String
    var style: Style = .primary
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(FTFonts.headlineBold)
                .foregroundStyle(style == .primary ? WatchColors.textPrimary : WatchColors.redAccent)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .background(Capsule().fill(style == .primary ? WatchColors.green : WatchColors.surface))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
private struct WatchPillButtonPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 6) {
            WatchPillButton(title: taps == 0 ? "Start Workout" : "Tapped \(taps)") { taps += 1 }
            WatchPillButton(title: "Cancel Workout", style: .destructive) { taps = 0 }
        }
    }
}

#Preview("Dark") {
    WatchPillButtonPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WatchPillButtonPreviewHost()
        .preferredColorScheme(.light)
}
#endif
