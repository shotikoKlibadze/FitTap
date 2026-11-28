import DesignSystem
import SwiftUI

/// "NEW BEST" in a small gold capsule: on a History row whose workout set a
/// record, and on each record's card in the workout's details.
struct NewBestTag: View {
    var body: some View {
        Text("New best")
            .font(FTFonts.caption2Bold)
            .textCase(.uppercase)
            .kerning(0.6)
            .foregroundStyle(FTColors.yellow)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(Capsule().fill(FTColors.yellowSurface))
    }
}

#if DEBUG
private struct NewBestTagPreviewHost: View {
    var body: some View {
        NewBestTag()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    NewBestTagPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    NewBestTagPreviewHost()
        .preferredColorScheme(.light)
}
#endif
