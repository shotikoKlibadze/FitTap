import SwiftUI

/// The heart of the cardio session: a speedometer for the heart. An arc
/// split into one segment per heart-rate zone, cool on the left to hot on
/// the right; the zone the heart rate is in lights up, and a knob rides the
/// arc to the exact spot. Inside sits the heart rate itself, as large as
/// the screen allows, in the zone's colour. Under the arc: the zone's name
/// in a pill, and how long the heart rate has been in it.
///
/// It is read at arm's length from a phone standing on a treadmill, so
/// everything changes by gliding: the knob travels along the arc, the
/// number rolls, the colours cross-fade.
///
/// Without a reading (no Watch, no permission) the number is "—", no
/// segment is lit and there is no knob. Never a fake 0.
///
/// The gauge knows nothing about beats per minute thresholds. The caller
/// works out the zone and how far along the arc the knob sits, so the
/// zones can come from Health.
public struct HeartRateGauge: View {
    /// Beats per minute now; nil when nothing measures it.
    let heartRate: Double?
    /// The zone the heart rate is in, counted from 1; nil without a reading.
    let zone: Int?
    /// Where the knob sits along the arc: 0 at its start, 1 at its end.
    /// Each zone takes an equal share, so with 5 zones the middle of zone
    /// 3 is 0.5.
    let position: Double
    let zoneCount: Int
    /// When the heart rate entered this zone; the line under the pill
    /// counts up from it. Nil hides the count.
    let zoneEnteredAt: Date?

    public init(heartRate: Double?, zone: Int?, position: Double, zoneCount: Int = 5, zoneEnteredAt: Date? = nil) {
        self.heartRate = heartRate
        self.zone = zone
        self.position = min(max(position, 0), 1)
        self.zoneCount = max(zoneCount, 1)
        self.zoneEnteredAt = zoneEnteredAt
    }

    /// The arc covers three quarters of a circle, open at the bottom.
    private static let sweep = 0.75
    /// Degrees from 3 o'clock, clockwise, to the arc's start at the lower left.
    private static let startDegrees = 135.0
    /// Trimmed off each end of a segment (as a share of the full circle),
    /// so neighbours don't touch once their round caps are drawn.
    private static let segmentInset = 0.014

    private let lineWidth: CGFloat = 12
    private let knobSize: CGFloat = 22
    /// The widest the gauge grows, so the tiles under it stay on screen.
    private let maxDiameter: CGFloat = 280

    private var color: Color {
        zone.map(FTColors.heartZone) ?? FTColors.textSecondary
    }

    public var body: some View {
        VStack(spacing: 8) {
            ZStack {
                ForEach(1...zoneCount, id: \.self) { number in
                    segment(number)
                }
                if zone != nil {
                    knob
                        .transition(.opacity)
                }
                reading
            }
            .aspectRatio(1, contentMode: .fit)
            .frame(maxWidth: maxDiameter)
            // The pill sits in the arc's open bottom.
            .overlay(alignment: .bottom) { zonePill }
            timeInZone
        }
        .frame(maxWidth: .infinity)
        // Slow enough to follow with the eyes while running.
        .animation(.smooth(duration: 0.8), value: position)
        .animation(.smooth(duration: 0.5), value: zone)
        .animation(.smooth(duration: 0.3), value: heartRate)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Heart rate")
        .accessibilityValue(accessibilityValue)
    }

    /// One zone's stretch of the arc: full colour when the heart rate is in
    /// it, turned down otherwise.
    private func segment(_ number: Int) -> some View {
        let length = Self.sweep / Double(zoneCount)
        return Circle()
            .trim(
                from: length * Double(number - 1) + Self.segmentInset,
                to: length * Double(number) - Self.segmentInset,
            )
            .stroke(
                number == zone ? FTColors.heartZone(number) : FTColors.heartZoneTrack(number),
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round),
            )
            .rotationEffect(.degrees(Self.startDegrees))
            // The stroke is centred on the circle, and the knob is wider
            // than the stroke: keep both inside the square.
            .padding(knobSize / 2)
    }

    /// Sits at 12 o'clock on the arc's centre line and is turned to its
    /// place, so a change of `position` slides it along the arc instead of
    /// cutting straight across.
    private var knob: some View {
        Circle()
            .fill(FTColors.textPrimary)
            .stroke(FTColors.background, lineWidth: 3)
            .frame(width: knobSize, height: knobSize)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .rotationEffect(.degrees(Self.startDegrees + 90 + 360 * Self.sweep * position))
    }

    private var reading: some View {
        VStack(spacing: 0) {
            FTIcons.heart
                .font(FTFonts.title3)
                .foregroundStyle(color)
                .symbolEffect(.breathe, options: .repeating, isActive: heartRate != nil)
            Text(heartRate.map { "\(Int($0.rounded()))" } ?? "—")
                .font(FTFonts.heroNumber)
                .monospacedDigit()
                .foregroundStyle(color)
                .contentTransition(.numericText(value: heartRate ?? 0))
                .lineLimit(1)
                .minimumScaleFactor(0.5)
            Text("bpm")
                .font(FTFonts.subheadline)
                .foregroundStyle(FTColors.textSecondary)
        }
        // Clear of the arc on both sides.
        .padding(.horizontal, knobSize + lineWidth)
    }

    private var zonePill: some View {
        Text(zone.map { "Zone \($0)" } ?? "Zone —")
            .font(FTFonts.subheadlineBold)
            // The screen's own colour reads on every zone fill, in both modes.
            .foregroundStyle(zone == nil ? FTColors.textSecondary : FTColors.background)
            .contentTransition(.numericText(value: Double(zone ?? 0)))
            .padding(.horizontal, 16)
            .padding(.vertical, 7)
            .background(Capsule().fill(zone == nil ? FTColors.surfaceSecondary : color))
    }

    @ViewBuilder
    private var timeInZone: some View {
        if let zoneEnteredAt, zone != nil {
            Text("\(Text(zoneEnteredAt, style: .timer)) in zone")
                .font(FTFonts.footnoteSemibold)
                .monospacedDigit()
                .foregroundStyle(FTColors.textSecondary)
        } else {
            Text("Waiting for heart rate")
                .font(FTFonts.footnoteSemibold)
                .foregroundStyle(FTColors.textSecondary)
        }
    }

    private var accessibilityValue: String {
        guard let heartRate, let zone else { return "No reading" }
        return "\(Int(heartRate.rounded())) beats per minute, zone \(zone)"
    }
}

#if DEBUG
private struct HeartRateGaugePreviewHost: View {
    /// One reading per zone, then none.
    private let readings: [Double?] = [112, 128, 146, 158, 178, nil]
    private let bounds: [Double] = [120, 137, 152, 168]
    @State private var index = 0
    @State private var enteredAt = Date.now

    private var heartRate: Double? { readings[index] }

    private var zone: Int? {
        heartRate.map { rate in bounds.filter { rate >= $0 }.count + 1 }
    }

    private var position: Double {
        guard let heartRate, let zone else { return 0 }
        let lower = zone == 1 ? 103 : bounds[zone - 2]
        let upper = zone == 5 ? 185 : bounds[zone - 1]
        return (Double(zone - 1) + min(max((heartRate - lower) / (upper - lower), 0), 1)) / 5
    }

    var body: some View {
        VStack(spacing: 24) {
            HeartRateGauge(heartRate: heartRate, zone: zone, position: position, zoneEnteredAt: enteredAt)
            PillButton(title: "Next reading", style: .secondary, size: .compact) {
                index = (index + 1) % readings.count
                enteredAt = .now
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    HeartRateGaugePreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    HeartRateGaugePreviewHost()
        .preferredColorScheme(.light)
}
#endif
