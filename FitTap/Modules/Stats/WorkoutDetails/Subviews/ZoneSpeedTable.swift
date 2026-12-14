import DesignSystem
import SwiftUI

/// A run's heart-rate zones in one card: a bar split by the time spent in
/// each zone, then a table of zone, beats per minute, average speed and
/// time, a thin line between rows.
struct ZoneSpeedTable: View {
    let zones: [RunDetailsItem.Zone]

    private let shape = RoundedRectangle(cornerRadius: 20, style: .continuous)

    var body: some View {
        VStack(spacing: 14) {
            ZoneShareBar(zones: zones)
            VStack(spacing: 0) {
                ZoneSpeedTableHeader()
                ForEach(zones) { zone in
                    Rectangle()
                        .fill(FTColors.divider)
                        .frame(height: 1)
                    ZoneSpeedTableRow(zone: zone)
                }
            }
        }
        .padding(16)
        .elevatedSurface(in: shape, elevation: .compact)
    }
}

/// Column widths shared by the header and the rows.
private enum ZoneSpeedColumns {
    static let range: CGFloat = 72
    static let speed: CGFloat = 76
    static let time: CGFloat = 60
}

/// Each zone's share of the run, side by side in its colour.
private struct ZoneShareBar: View {
    let zones: [RunDetailsItem.Zone]

    private let spacing: CGFloat = 3

    var body: some View {
        GeometryReader { proxy in
            let shown = zones.filter { $0.seconds > 0 }
            let total = max(shown.reduce(0) { $0 + $1.seconds }, 1)
            let room = max(proxy.size.width - spacing * CGFloat(max(shown.count - 1, 0)), 0)
            HStack(spacing: spacing) {
                ForEach(shown) { zone in
                    Capsule()
                        .fill(FTColors.heartZone(zone.number))
                        .frame(width: room * zone.seconds / total)
                }
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}

private struct ZoneSpeedTableHeader: View {
    var body: some View {
        HStack(spacing: 8) {
            Text("ZONE")
                .frame(maxWidth: .infinity, alignment: .leading)
            Text("BPM")
                .frame(width: ZoneSpeedColumns.range, alignment: .trailing)
            Text("AVG SPEED")
                .frame(width: ZoneSpeedColumns.speed, alignment: .trailing)
            Text("TIME")
                .frame(width: ZoneSpeedColumns.time, alignment: .trailing)
        }
        .font(FTFonts.caption2Semibold)
        .tracking(0.6)
        .foregroundStyle(FTColors.textSecondary)
        .lineLimit(1)
        .padding(.bottom, 8)
    }
}

private struct ZoneSpeedTableRow: View {
    let zone: RunDetailsItem.Zone

    var body: some View {
        HStack(spacing: 8) {
            HStack(spacing: 8) {
                Circle()
                    .fill(FTColors.heartZone(zone.number))
                    .frame(width: 7, height: 7)
                Text("Zone \(zone.number)")
                    .font(FTFonts.bodySemibold)
                    .foregroundStyle(FTColors.heartZone(zone.number))
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Text(zone.range)
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
                .frame(width: ZoneSpeedColumns.range, alignment: .trailing)
            Text(zone.speed)
                .font(FTFonts.bodySemibold)
                .foregroundStyle(FTColors.blue)
                .frame(width: ZoneSpeedColumns.speed, alignment: .trailing)
            Text(zone.time)
                .font(FTFonts.bodySemibold)
                .foregroundStyle(FTColors.textPrimary)
                .frame(width: ZoneSpeedColumns.time, alignment: .trailing)
        }
        .monospacedDigit()
        .lineLimit(1)
        .padding(.vertical, 12)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
private struct ZoneSpeedTablePreviewHost: View {
    /// Tap to drop the hottest zone, as an easy run would show.
    @State private var count = RunDetailsItem.sample.zones.count

    var body: some View {
        ZoneSpeedTable(zones: Array(RunDetailsItem.sample.zones.prefix(count)))
            .onTapGesture { count = count > 1 ? count - 1 : RunDetailsItem.sample.zones.count }
            .padding(16)
            .frame(maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    ZoneSpeedTablePreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ZoneSpeedTablePreviewHost()
        .preferredColorScheme(.light)
}
#endif
