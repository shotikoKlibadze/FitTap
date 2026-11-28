import SwiftUI

/// The top of a workout in progress: a ring with the share of sets done and
/// the percentage inside, how far along in words, and the time since it
/// started — big, on the right, counting by itself.
///
/// While the workout is recorded with a heart-rate sensor (Apple Watch,
/// AirPods Pro 3, a strap), a second row shows the heart rate now and the
/// active calories so far, side by side. Without either number the row
/// isn't there and the card looks as it always did.
public struct WorkoutProgressCard: View {
    /// 0…1 — sets done over sets planned.
    let progress: Double
    /// "3 of 7 sets".
    let title: String
    /// "2 exercises left".
    let subtitle: String
    let startedAt: Date
    /// Beats per minute now.
    let heartRate: Double?
    /// Active kilocalories so far.
    let activeEnergy: Double?

    public init(progress: Double, title: String, subtitle: String, startedAt: Date, heartRate: Double? = nil, activeEnergy: Double? = nil) {
        self.progress = min(max(progress, 0), 1)
        self.title = title
        self.subtitle = subtitle
        self.startedAt = startedAt
        self.heartRate = heartRate
        self.activeEnergy = activeEnergy
    }

    private let ringSize: CGFloat = 68
    private let ringWidth: CGFloat = 7

    private var hasHealth: Bool {
        heartRate != nil || activeEnergy != nil
    }

    public var body: some View {
        VStack(spacing: 14) {
            progressRow
            if hasHealth {
                healthRow
                    .transition(.opacity)
            }
        }
        .padding(16)
        .elevatedSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .animation(.smooth(duration: 0.4), value: progress)
        .animation(.smooth(duration: 0.3), value: hasHealth)
        .animation(.smooth(duration: 0.3), value: heartRate)
        .animation(.smooth(duration: 0.3), value: activeEnergy)
    }

    /// Heart rate and calories, each in half the width so the row stays
    /// balanced; one alone sits in the middle.
    private var healthRow: some View {
        VStack(spacing: 12) {
            Rectangle()
                .fill(FTColors.divider)
                .frame(height: 1)
            HStack(spacing: 0) {
                if let heartRate {
                    WorkoutHealthReading(icon: FTIcons.heart, color: FTColors.redAccent, value: heartRate, unit: "bpm", pulses: true)
                }
                if heartRate != nil, activeEnergy != nil {
                    Rectangle()
                        .fill(FTColors.divider)
                        .frame(width: 1, height: 20)
                }
                if let activeEnergy {
                    WorkoutHealthReading(icon: FTIcons.flame, color: FTColors.yellow, value: activeEnergy, unit: "kcal")
                }
            }
        }
    }

    private var progressRow: some View {
        HStack(spacing: 14) {
            ring

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(FTFonts.headline)
                    .foregroundStyle(FTColors.textPrimary)
                    .contentTransition(.numericText())
                Text(subtitle)
                    .font(FTFonts.footnote)
                    .foregroundStyle(FTColors.textSecondary)
                    .contentTransition(.numericText())
            }
            .lineLimit(1)

            Spacer(minLength: 8)

            VStack(alignment: .trailing, spacing: 0) {
                // Counts up from the start on its own — no timer to drive.
                Text(timerInterval: startedAt...Date.distantFuture, countsDown: false)
                    .font(FTFonts.largeTitleBold)
                    .foregroundStyle(FTColors.textPrimary)
                    .monospacedDigit()
                    .multilineTextAlignment(.trailing)
                    // Each digit rolls to the next instead of snapping.
                    .contentTransition(.numericText(countsDown: false))
                Text("elapsed")
                    .font(FTFonts.caption)
                    .foregroundStyle(FTColors.textSecondary)
            }
            .fixedSize()
        }
    }

    private var ring: some View {
        ZStack {
            Circle()
                .stroke(FTColors.surfaceSecondary, lineWidth: ringWidth)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(FTColors.greenAccent, style: StrokeStyle(lineWidth: ringWidth, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(Int((progress * 100).rounded()))%")
                .font(FTFonts.subheadlineSemibold)
                .foregroundStyle(FTColors.textPrimary)
                .monospacedDigit()
                .contentTransition(.numericText())
        }
        .frame(width: ringSize, height: ringSize)
    }
}

#if DEBUG
private struct WorkoutProgressCardPreviewHost: View {
    @State private var done = 3
    @State private var isRecording = true
    @State private var heartRate = 142.0
    @State private var activeEnergy = 186.0
    private let total = 7
    private let startedAt = Date.now.addingTimeInterval(-(18 * 60 + 42))

    var body: some View {
        VStack(spacing: 20) {
            WorkoutProgressCard(
                progress: Double(done) / Double(total),
                title: "\(done) of \(total) sets",
                subtitle: done == total ? "All done" : "\(max(1, (total - done + 1) / 2)) exercises left",
                startedAt: startedAt,
                heartRate: isRecording ? heartRate : nil,
                activeEnergy: isRecording ? activeEnergy : nil,
            )
            HStack(spacing: 10) {
                PillButton(title: "− Set", style: .secondary, size: .compact) { done = max(0, done - 1) }
                PillButton(title: "+ Set", style: .secondary, size: .compact) {
                    done = min(total, done + 1)
                    heartRate = Double.random(in: 120...170)
                    activeEnergy += 12
                }
            }
            // Without a Watch or a sensor the row isn't there.
            PillButton(title: isRecording ? "No sensor" : "Sensor on", style: .secondary, size: .compact) {
                isRecording.toggle()
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    WorkoutProgressCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutProgressCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
