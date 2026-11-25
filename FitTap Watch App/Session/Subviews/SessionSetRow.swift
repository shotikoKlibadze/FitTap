import DesignFonts
import SwiftUI

/// One set while working out: its number, reps and weight, and the check
/// that logs it, on a fade of the workout's colour. A checked set's words
/// dim; the check keeps its own green.
struct SessionSetRow: View {
    let number: Int
    /// "10 × 20".
    let title: String
    let status: WatchCompletionButton.Status
    /// The workout's colour.
    let color: Color
    let onChange: (WatchCompletionButton.Status) -> Void

    var body: some View {
        HStack(spacing: 8) {
            Text("\(number)")
                .font(FTFonts.footnoteSemibold)
                .foregroundStyle(WatchColors.textSecondary)
                .frame(width: 12)
            Text(title)
                .font(FTFonts.headlineBold)
                .foregroundStyle(status == .open ? WatchColors.textPrimary : WatchColors.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 4)
            WatchCompletionButton(status: status, onChange: onChange)
        }
        .padding(.leading, 12)
        .padding(.trailing, 5)
        .padding(.vertical, 5)
        .background(SessionPillBackground(color: color, isChecked: status != .open))
    }
}

#if DEBUG
private struct SessionSetRowPreviewHost: View {
    @State private var status = WatchCompletionButton.Status.open

    var body: some View {
        // Tap the check to log it; hold it for done or failed.
        SessionSetRow(number: 1, title: "10 × 20", status: status, color: .pink) { status = $0 }
    }
}

#Preview("Dark") {
    SessionSetRowPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionSetRowPreviewHost()
        .preferredColorScheme(.light)
}
#endif
