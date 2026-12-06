import DesignSystem
import SwiftUI

/// A run in progress, read at arm's length from a phone on the treadmill.
/// The heart-rate gauge takes the top; under it four tiles: active
/// calories, speed, distance and time. Those are on screen at once; below
/// them, a scroll away, the time spent in each heart-rate zone, counting
/// live. "Finish Run" stays pinned at the bottom.
///
/// The zone's colour runs through the screen: the lit gauge segment, the
/// heart-rate number, the zone pill and the speed all take it, so one
/// glance says how hard the run is right now.
///
/// The name with a close button is pinned at the top. The ✕ always asks
/// before leaving: it morphs into "End this run?" at its corner over a
/// dimmed screen, because a stray tap mid-run would throw the run away.
struct CardioWorkoutSessionView: View {
    let title: String
    /// The workout's color, as the dot before its name.
    let color: Color
    @Binding var isConfirmingExit: Bool
    /// Beats per minute now; nil when nothing measures it.
    let heartRate: Double?
    /// The heart-rate zone, counted from 1; nil without a reading.
    let zone: Int?
    let zoneCount: Int
    /// How far along the gauge the knob sits, 0…1.
    let gaugePosition: Double
    /// When the heart rate entered the zone.
    let zoneEnteredAt: Date?
    /// Every zone and the time spent in it.
    let zoneRows: [HeartRateZoneRow]
    /// Formatted, or "—" when nothing measures them.
    let activeEnergy: String
    let speed: String
    let distance: String
    let startedAt: Date
    /// "End Run" in the exit confirmation.
    let onEndWorkout: () -> Void
    let onFinish: () -> Void

    private let gutter: CGFloat = 16
    /// The title row's height, so the floating ✕ lines up with its slot.
    private let titleRowHeight: CGFloat = 44
    private let closeSize = GlassCloseConfirmation.collapsedSize
    private let tileSpacing: CGFloat = 8

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                HeartRateGauge(
                    heartRate: heartRate,
                    zone: zone,
                    position: gaugePosition,
                    zoneCount: zoneCount,
                    zoneEnteredAt: zoneEnteredAt,
                )
                tiles
                VStack(alignment: .leading, spacing: 8) {
                    SectionHeader(title: "Heart Rate Zones")
                    HeartRateZoneList(rows: zoneRows)
                }
            }
        }
        .contentMargins(.horizontal, gutter, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        // Stays put when everything fits, which is the normal case.
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .top, spacing: 0) {
            header
        }
        .bottomActionBar {
            GlassPillButton(title: "Finish Run", action: onFinish)
        }
        // Dims everything — header and Finish included — behind the open card.
        .overlay {
            if isConfirmingExit {
                FTColors.scrim
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture(perform: keepGoing)
                    .transition(.opacity)
            }
        }
        .overlay(alignment: .topTrailing) {
            GlassCloseConfirmation(
                isExpanded: $isConfirmingExit,
                title: "End this run?",
                message: "A run you end early isn't saved.",
                actions: [
                    AppAlertAction("End Run", style: .destructive, action: onEndWorkout),
                    AppAlertAction("Keep Going", style: .primary),
                ],
            )
            .padding(.top, 8 + (titleRowHeight - closeSize) / 2)
            .padding(.trailing, gutter)
        }
        .background(FTColors.background)
    }

    private var tiles: some View {
        VStack(spacing: tileSpacing) {
            HStack(spacing: tileSpacing) {
                StatTile(title: "Active", icon: FTIcons.flame, value: .text(activeEnergy), unit: "kcal", color: FTColors.yellow)
                StatTile(
                    title: "Speed",
                    value: .text(speed),
                    unit: "km/h",
                    color: zone.map { FTColors.heartZone($0) } ?? FTColors.textPrimary,
                )
            }
            HStack(spacing: tileSpacing) {
                StatTile(title: "Distance", value: .text(distance), unit: "km")
                StatTile(title: "Time", value: .timer(since: startedAt))
            }
        }
    }

    private func keepGoing() {
        withAnimation(.smooth(duration: 0.3)) { isConfirmingExit = false }
    }

    /// Pinned over the content, with no background of its own.
    private var header: some View {
        HStack(spacing: 8) {
            Circle()
                .fill(color)
                .frame(width: 8, height: 8)
            Text(title)
                .font(FTFonts.title3Bold)
                .foregroundStyle(FTColors.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            // Holds the ✕'s place; the ✕ itself floats in an overlay.
            Color.clear
                .frame(width: closeSize, height: closeSize)
        }
        .frame(height: titleRowHeight)
        .padding(.horizontal, gutter)
        .padding(.top, 8)
        .padding(.bottom, 12)
    }
}

#if DEBUG
private struct CardioWorkoutSessionViewPreviewHost: View {
    /// One moment of a run per zone, then one with no Watch.
    private struct Moment {
        let heartRate: Double?
        let activeEnergy: String
        let speed: String
        let distance: String
    }

    private let moments = [
        Moment(heartRate: 112, activeEnergy: "18", speed: "8.0", distance: "0.30"),
        Moment(heartRate: 128, activeEnergy: "82", speed: "9.0", distance: "1.25"),
        Moment(heartRate: 146, activeEnergy: "165", speed: "10.0", distance: "2.38"),
        Moment(heartRate: 158, activeEnergy: "246", speed: "11.0", distance: "3.61"),
        Moment(heartRate: 178, activeEnergy: "331", speed: "12.5", distance: "4.95"),
        Moment(heartRate: nil, activeEnergy: "—", speed: "—", distance: "—"),
    ]
    private let zones = HeartRateZones.estimated(age: 30)
    private let startedAt = Date.now.addingTimeInterval(-(8 * 60 + 40))

    @State private var index = 0
    @State private var zoneEnteredAt = Date.now
    @State private var isConfirmingExit = false
    /// Seconds in each zone before the current stay.
    @State private var zoneTimes: [Int: TimeInterval] = [1: 312, 2: 205]

    private var zoneRows: [HeartRateZoneRow] {
        let current = moments[index].heartRate.map(zones.zone(for:))
        let starts = zones.lowerBounds.map { Int($0) }
        return (1...zones.count).map { number in
            HeartRateZoneRow(
                zone: number,
                range: number == 1 ? "<\(starts[0])"
                    : number == zones.count ? "\(starts[number - 2])+"
                    : "\(starts[number - 2])–\(starts[number - 1] - 1)",
                time: zoneTimes[number] ?? 0,
                runningSince: number == current ? zoneEnteredAt : nil,
            )
        }
    }

    var body: some View {
        let moment = moments[index]
        CardioWorkoutSessionView(
            title: "Treadmill Run",
            color: FTColors.greenAccent,
            isConfirmingExit: $isConfirmingExit,
            heartRate: moment.heartRate,
            zone: moment.heartRate.map(zones.zone(for:)),
            zoneCount: zones.count,
            gaugePosition: moment.heartRate.map(zones.position(of:)) ?? 0,
            zoneEnteredAt: zoneEnteredAt,
            zoneRows: zoneRows,
            activeEnergy: moment.activeEnergy,
            speed: moment.speed,
            distance: moment.distance,
            startedAt: startedAt,
            onEndWorkout: {},
            // Finish steps to the next zone, so the glide can be watched.
            onFinish: {
                if let zone = moment.heartRate.map(zones.zone(for:)) {
                    zoneTimes[zone, default: 0] += Date.now.timeIntervalSince(zoneEnteredAt)
                }
                index = (index + 1) % moments.count
                zoneEnteredAt = .now
            },
        )
    }
}

#Preview("Dark") {
    CardioWorkoutSessionViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    CardioWorkoutSessionViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
