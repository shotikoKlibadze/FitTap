import DesignFonts
import SwiftUI

/// One day of the Watch's week strip: the day number over the workout's dot.
/// A day with a workout is raised onto the surface color; an empty day lies
/// flat and darker. No cell draws a border: the strip slides one green ring
/// in `shape` over whichever cell is selected — the cell doesn't know.
struct WatchDayCell: View {
    let day: Int
    let dotColor: Color?
    let status: WatchDayStatus
    let isToday: Bool
    let action: () -> Void

    static let height: CGFloat = 40
    /// The cell's outline, so the selection ring drawn by the strip matches it.
    static let shape = RoundedRectangle(cornerRadius: 10, style: .continuous)

    private let shape = Self.shape

    var body: some View {
        Button(action: action) {
            VStack(spacing: 5) {
                Text("\(day)")
                    .font(isBright ? FTFonts.footnoteBold : FTFonts.footnote)
                    .foregroundStyle(isBright ? WatchColors.textPrimary : WatchColors.textSecondary)
                    .monospacedDigit()
                WorkoutDot(status: status, color: dotColor)
                    .frame(width: 6, height: 6)
            }
            .frame(maxWidth: .infinity)
            .frame(height: Self.height)
            .background(shape.fill(status.hasWorkout ? WatchColors.surface : WatchColors.background))
            .contentShape(shape)
        }
        .buttonStyle(.plain)
    }

    /// Days that matter read bright: a workout on it, or today.
    private var isBright: Bool {
        status.hasWorkout || isToday
    }
}

#if DEBUG
private struct WatchDayCellPreviewHost: View {
    @State private var taps = 0

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 3) {
                WatchDayCell(day: 7, dotColor: .blue, status: .done, isToday: false) { taps += 1 }
                WatchDayCell(day: 8, dotColor: nil, status: .free, isToday: true) { taps += 1 }
                WatchDayCell(day: 9, dotColor: .pink, status: .planned, isToday: false) { taps += 1 }
                WatchDayCell(day: 10, dotColor: nil, status: .free, isToday: false) { taps += 1 }
                WatchDayCell(day: 11, dotColor: .green, status: .missed, isToday: false) { taps += 1 }
            }
            Text("Taps: \(taps)")
                .font(FTFonts.footnote)
                .foregroundStyle(WatchColors.textSecondary)
        }
    }
}

#Preview("Dark") {
    WatchDayCellPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WatchDayCellPreviewHost()
        .preferredColorScheme(.light)
}
#endif
