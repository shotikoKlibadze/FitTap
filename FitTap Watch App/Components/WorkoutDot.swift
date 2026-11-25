import DesignFonts
import SwiftUI

/// The workout's dot, as on the iPhone: filled when done, a ring in the
/// workout's color when planned, a red dashed ring when missed, nothing on a
/// day without a workout. The owner sizes it.
struct WorkoutDot: View {
    let status: WatchDayStatus
    let color: Color?

    var body: some View {
        switch status {
        case .done:
            Circle().fill(color ?? WatchColors.textSecondary)
        case .planned:
            Circle().strokeBorder(color ?? WatchColors.separator, lineWidth: 1.5)
        case .missed:
            Circle().strokeBorder(WatchColors.red, style: StrokeStyle(lineWidth: 1.5, dash: [2, 1.5]))
        case .free, .passed:
            Color.clear
        }
    }
}

#if DEBUG
private struct WorkoutDotPreviewHost: View {
    var body: some View {
        HStack(spacing: 12) {
            ForEach([WatchDayStatus.done, .planned, .missed], id: \.self) { status in
                WorkoutDot(status: status, color: .pink)
                    .frame(width: 10, height: 10)
            }
        }
    }
}

#Preview("Dark") {
    WorkoutDotPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutDotPreviewHost()
        .preferredColorScheme(.light)
}
#endif
