import SwiftUI

/// One live number on the cardio session, in a tile of its own: a small
/// label on top ("SPEED"), the value large underneath, its unit beside it.
/// Four of them sit in a two-by-two grid under the heart-rate gauge, each
/// big enough to read at arm's length.
///
/// The value is text the caller already formatted ("8.0", or "—" when
/// nothing measures it), or a clock counting up from a moment by itself.
public struct StatTile: View {
    /// What the tile shows large.
    public enum Value: Equatable {
        /// A formatted number; "—" when there is no reading.
        case text(String)
        /// Time since this moment, counting by itself: "8:40".
        case timer(since: Date)
    }

    let title: String
    /// Optional glyph before the label, in the value's colour.
    let icon: Image?
    let value: Value
    /// "kcal", "km/h"; nil for a value that needs none.
    let unit: String?
    /// The value's colour. Changing it cross-fades.
    let color: Color

    public init(title: String, icon: Image? = nil, value: Value, unit: String? = nil, color: Color = FTColors.textPrimary) {
        self.title = title
        self.icon = icon
        self.value = value
        self.unit = unit
        self.color = color
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 4) {
                if let icon {
                    icon
                        .font(FTFonts.caption2)
                        .foregroundStyle(color)
                }
                Text(title)
                    .font(FTFonts.caption2Bold)
                    .tracking(0.8)
                    .textCase(.uppercase)
                    .foregroundStyle(FTColors.textSecondary)
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                valueText
                    .font(FTFonts.largeTitleBold)
                    .monospacedDigit()
                    .foregroundStyle(color)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                if let unit {
                    Text(unit)
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .elevatedSurface(in: RoundedRectangle(cornerRadius: 18, style: .continuous), elevation: .compact)
        .animation(.smooth(duration: 0.3), value: value)
        .animation(.smooth(duration: 0.5), value: color)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var valueText: some View {
        switch value {
        case .text(let text):
            Text(text)
                .contentTransition(.numericText())
        case .timer(let start):
            Text(start, style: .timer)
        }
    }
}

#if DEBUG
private struct StatTilePreviewHost: View {
    @State private var zone = 1
    @State private var hasReadings = true
    private let startedAt = Date.now.addingTimeInterval(-(8 * 60 + 40))

    var body: some View {
        VStack(spacing: 24) {
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    StatTile(
                        title: "Active",
                        icon: FTIcons.flame,
                        value: .text(hasReadings ? "\(zone * 82)" : "—"),
                        unit: "kcal",
                        color: FTColors.yellow,
                    )
                    StatTile(
                        title: "Speed",
                        value: .text(hasReadings ? "\(7 + zone).0" : "—"),
                        unit: "km/h",
                        color: hasReadings ? FTColors.heartZone(zone) : FTColors.textPrimary,
                    )
                }
                HStack(spacing: 8) {
                    StatTile(title: "Distance", value: .text(hasReadings ? "1.25" : "—"), unit: "km")
                    StatTile(title: "Time", value: .timer(since: startedAt))
                }
            }
            HStack(spacing: 8) {
                PillButton(title: "Next zone", style: .secondary, size: .compact) { zone = zone % 5 + 1 }
                PillButton(title: hasReadings ? "No readings" : "Readings", style: .secondary, size: .compact) { hasReadings.toggle() }
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    StatTilePreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    StatTilePreviewHost()
        .preferredColorScheme(.light)
}
#endif
