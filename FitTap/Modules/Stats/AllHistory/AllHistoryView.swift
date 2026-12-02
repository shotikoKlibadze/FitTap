import DesignSystem
import SwiftUI

/// All of History. For now only a "coming soon" note in the middle of the
/// screen; the title is in the toolbar.
struct AllHistoryView: View {
    var body: some View {
        VStack(spacing: 8) {
            Text("Coming soon")
                .font(FTFonts.title3Semibold)
                .foregroundStyle(FTColors.textPrimary)
            Text("All your workouts in one place.")
                .font(FTFonts.subheadline)
                .foregroundStyle(FTColors.textSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.horizontal, 16)
        .background(FTColors.background)
    }
}

#if DEBUG
private struct AllHistoryViewPreviewHost: View {
    var body: some View {
        AllHistoryView()
    }
}

#Preview("Dark") {
    AllHistoryViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AllHistoryViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
