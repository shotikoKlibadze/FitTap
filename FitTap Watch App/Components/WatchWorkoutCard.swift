import DesignFonts
import SwiftUI

/// A day's workout: the dot and name large, what's in it underneath —
/// "Push Day", "3 exercises · 7 sets".
struct WatchWorkoutCard: View {
    let title: String
    let dotColor: Color
    let status: WatchDayStatus
    let summary: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(spacing: 6) {
                WorkoutDot(status: status, color: dotColor)
                    .frame(width: 9, height: 9)
                Text(title)
                    .font(FTFonts.title3Bold)
                    .foregroundStyle(WatchColors.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
            }
            Text(summary)
                .font(FTFonts.footnote)
                .foregroundStyle(WatchColors.textSecondary)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 18, style: .continuous).fill(WatchColors.surface))
    }
}

#if DEBUG
private struct WatchWorkoutCardPreviewHost: View {
    var body: some View {
        WatchWorkoutCard(
            title: "Push Day",
            dotColor: .pink,
            status: .planned,
            summary: "3 exercises · 7 sets",
        )
    }
}

#Preview("Dark") {
    WatchWorkoutCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WatchWorkoutCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
