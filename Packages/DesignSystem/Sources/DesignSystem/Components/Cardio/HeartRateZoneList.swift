import SwiftUI

/// Time in each heart-rate zone during a run, live. One row per zone: its
/// name in the zone's colour, a bar as long as its share of the time
/// (the longest zone fills the bar's room), the time, and the beats per
/// minute it covers. The zone the heart rate is in now keeps counting
/// every second, and its bar grows with it.
public struct HeartRateZoneList: View {
    let rows: [HeartRateZoneRow]

    public init(rows: [HeartRateZoneRow]) {
        self.rows = rows
    }

    public var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let times = rows.map { $0.time(at: context.date) }
            let longest = max(times.max() ?? 0, 1)
            VStack(spacing: 14) {
                ForEach(Array(rows.enumerated()), id: \.element.id) { index, row in
                    HeartRateZoneListRow(
                        row: row,
                        time: times[index],
                        share: times[index] / longest,
                    )
                }
            }
        }
        .padding(16)
        .elevatedSurface(in: RoundedRectangle(cornerRadius: 18, style: .continuous), elevation: .compact)
    }
}

/// One zone's line: name, bar, time, range.
private struct HeartRateZoneListRow: View {
    let row: HeartRateZoneRow
    let time: TimeInterval
    /// This zone's time against the longest zone's, 0…1.
    let share: Double

    private let barHeight: CGFloat = 8
    /// Wide enough for "Zone 5" in the callout font, so the bars line up.
    private let nameWidth: CGFloat = 64

    private var color: Color { FTColors.heartZone(row.zone) }

    var body: some View {
        HStack(spacing: 12) {
            Text("Zone \(row.zone)")
                .font(FTFonts.calloutSemibold)
                .foregroundStyle(color)
                .frame(width: nameWidth, alignment: .leading)
            bar
            Text(Duration.seconds(time.rounded(.down)).formatted(.time(pattern: .minuteSecond)))
                .font(FTFonts.bodySemibold)
                .monospacedDigit()
                .foregroundStyle(FTColors.textPrimary)
                .contentTransition(.numericText())
            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(row.range)
                    .font(FTFonts.footnote)
                    .monospacedDigit()
                Text("bpm")
                    .font(FTFonts.caption2)
            }
            .foregroundStyle(FTColors.textSecondary)
            .frame(minWidth: 78, alignment: .trailing)
        }
        .animation(.smooth(duration: 0.8), value: share)
        .animation(.smooth(duration: 0.3), value: time)
        .accessibilityElement(children: .combine)
    }

    /// Never shorter than a dot, so a zone with no time still shows its
    /// colour.
    private var bar: some View {
        GeometryReader { proxy in
            Capsule()
                .fill(color)
                .frame(width: max(barHeight, proxy.size.width * share))
        }
        .frame(height: barHeight)
    }
}

#if DEBUG
private struct HeartRateZoneListPreviewHost: View {
    private let ranges = ["<137", "138–148", "149–159", "160–170", "171+"]
    @State private var times: [TimeInterval] = [1226, 595, 343, 590, 63]
    /// The zone the heart rate is in now; "Next zone" moves it on.
    @State private var current = 3
    @State private var enteredAt = Date.now

    var body: some View {
        VStack(spacing: 16) {
            HeartRateZoneList(rows: ranges.indices.map { index in
                HeartRateZoneRow(
                    zone: index + 1,
                    range: ranges[index],
                    time: times[index],
                    runningSince: index + 1 == current ? enteredAt : nil,
                )
            })
            Button("Next zone") {
                times[current - 1] += Date.now.timeIntervalSince(enteredAt)
                current = current % ranges.count + 1
                enteredAt = .now
            }
            .font(FTFonts.body)
            .foregroundStyle(FTColors.textPrimary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    HeartRateZoneListPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    HeartRateZoneListPreviewHost()
        .preferredColorScheme(.light)
}
#endif
