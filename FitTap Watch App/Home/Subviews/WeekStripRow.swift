import DesignFonts
import SwiftUI

/// The seven days of this week side by side, each with its weekday letter on
/// top. Tapping a day selects it, and one green ring glides from the old day
/// to the new one — as on the iPhone's week strip.
struct WeekStripRow: View {
    let days: [WatchStripDay]
    let onSelect: (Date) -> Void

    @Namespace private var cells

    var body: some View {
        HStack(spacing: 3) {
            ForEach(days) { day in
                VStack(spacing: 3) {
                    Text(day.letter)
                        .font(.system(size: 8))
                        // caption2 is the smallest font token; the letters
                        // read one step smaller still.
                        .dynamicTypeSize(.xSmall)
                        .foregroundStyle(WatchColors.textSecondary)
                    WatchDayCell(
                        day: day.number,
                        dotColor: day.dotColor,
                        status: day.status,
                        isToday: day.isToday,
                    ) {
                        select(day.id)
                    }
                    // Every cell is a source; the ring reads whichever matches.
                    .matchedGeometryEffect(id: day.id, in: cells, isSource: true)
                }
            }
        }
        .overlay { selectionRing }
    }

    private func select(_ day: Date) {
        withAnimation(.smooth(duration: 0.35)) {
            onSelect(day)
        }
    }

    /// The one ring in the row, laid over the selected cell. It is never a
    /// source, so moving the selection only changes which cell's geometry it
    /// reads — and the ring glides there.
    @ViewBuilder
    private var selectionRing: some View {
        if let selected = days.first(where: \.isSelected) {
            WatchDayCell.shape
                .strokeBorder(WatchColors.greenAccent, lineWidth: 2)
                .matchedGeometryEffect(id: selected.id, in: cells, isSource: false)
                .allowsHitTesting(false)
                .transition(.opacity)
        }
    }
}

#if DEBUG
private struct WeekStripRowPreviewHost: View {
    @State private var selected = WatchStripDay.samples[1].id

    var body: some View {
        WeekStripRow(
            days: WatchStripDay.samples.map { day in
                var day = day
                day.isSelected = day.id == selected
                return day
            },
            onSelect: { selected = $0 },
        )
    }
}

#Preview("Dark") {
    WeekStripRowPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WeekStripRowPreviewHost()
        .preferredColorScheme(.light)
}
#endif
