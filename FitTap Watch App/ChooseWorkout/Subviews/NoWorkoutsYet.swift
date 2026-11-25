import DesignFonts
import SwiftUI

/// The workout list is empty: workouts are made on the iPhone.
struct NoWorkoutsYet: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("No workouts yet")
                .font(FTFonts.title3Bold)
                .foregroundStyle(WatchColors.textSecondary)
            Text("Create one on your iPhone")
                .font(FTFonts.footnote)
                .foregroundStyle(WatchColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#if DEBUG
private struct NoWorkoutsYetPreviewHost: View {
    var body: some View {
        NoWorkoutsYet()
    }
}

#Preview("Dark") {
    NoWorkoutsYetPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    NoWorkoutsYetPreviewHost()
        .preferredColorScheme(.light)
}
#endif
