import DesignFonts
import SwiftUI

/// The Watch's "add something" button: the iPhone's dashed `AddButton` at
/// the size of `WatchPillButton`. A green plus circle and a title inside a
/// full-width dashed capsule.
struct WatchAddButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Circle()
                    .fill(WatchColors.green)
                    .frame(width: 24, height: 24)
                    .overlay {
                        Image(systemName: "plus")
                            .font(FTFonts.footnoteBold)
                            .foregroundStyle(WatchColors.textPrimary)
                    }
                Text(title)
                    .font(FTFonts.headlineBold)
                    .foregroundStyle(WatchColors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 44)
            .background {
                // The border is drawn inside the capsule, so no edge of it
                // is ever cut off by what's around the button.
                Capsule()
                    .fill(WatchColors.surface)
                    .strokeBorder(WatchColors.separator, style: StrokeStyle(lineWidth: 1, dash: [5, 4]))
            }
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

#if DEBUG
private struct WatchAddButtonPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        WatchAddButton(title: taps == 0 ? "Add Workout" : "Tapped \(taps)") { taps += 1 }
    }
}

#Preview("Dark") {
    WatchAddButtonPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WatchAddButtonPreviewHost()
        .preferredColorScheme(.light)
}
#endif
