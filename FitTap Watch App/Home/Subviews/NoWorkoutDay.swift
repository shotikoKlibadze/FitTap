import DesignFonts
import SwiftUI

/// The selected day has nothing on it: which day, then "No workout", in a
/// card the size of `WatchWorkoutCard`, so the screen doesn't jump between
/// a day with a workout and one without.
struct NoWorkoutDay: View {
    /// "Today", "Wed, Sep 9".
    let dayTitle: String

    var body: some View {
        // The workout card's two lines, the other way up: the small line
        // first, the large one under it. Same fonts, spacing, padding and
        // shape, so the same height.
        VStack(alignment: .leading, spacing: 2) {
            Text(dayTitle)
                .font(FTFonts.footnote)
                .foregroundStyle(WatchColors.textSecondary)
                .lineLimit(1)
            Text("No workout")
                .font(FTFonts.title3Bold)
                .foregroundStyle(WatchColors.textSecondary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(WatchColors.surface))
    }
}

#if DEBUG
private struct NoWorkoutDayPreviewHost: View {
    var body: some View {
        NoWorkoutDay(dayTitle: "Wed, Sep 9")
    }
}

#Preview("Dark") {
    NoWorkoutDayPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    NoWorkoutDayPreviewHost()
        .preferredColorScheme(.light)
}
#endif
