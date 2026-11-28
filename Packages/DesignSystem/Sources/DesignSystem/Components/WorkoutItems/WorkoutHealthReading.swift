import SwiftUI

/// One live health number in `WorkoutProgressCard`'s bottom row: an icon in
/// its colour, the value, and its unit. "♥ 142 bpm", "🔥 186 kcal".
struct WorkoutHealthReading: View {
    let icon: Image
    let color: Color
    let value: Double
    let unit: String
    /// The heart beats gently; the flame stays still.
    var pulses = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            icon
                .font(FTFonts.footnote)
                .foregroundStyle(color)
                .symbolEffect(.breathe, options: .repeating, isActive: pulses)
            Text("\(Int(value.rounded()))")
                .font(FTFonts.title3Bold)
                .foregroundStyle(color)
                .monospacedDigit()
                .contentTransition(.numericText(value: value))
            Text(unit)
                .font(FTFonts.caption)
                .foregroundStyle(FTColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }
}

#if DEBUG
private struct WorkoutHealthReadingPreviewHost: View {
    @State private var heartRate = 142.0

    var body: some View {
        VStack(spacing: 20) {
            HStack {
                WorkoutHealthReading(icon: FTIcons.heart, color: FTColors.redAccent, value: heartRate, unit: "bpm", pulses: true)
                WorkoutHealthReading(icon: FTIcons.flame, color: FTColors.yellow, value: 186, unit: "kcal")
            }
            PillButton(title: "Next reading", style: .secondary, size: .compact) {
                heartRate = Double.random(in: 110...170)
            }
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
        .animation(.smooth, value: heartRate)
    }
}

#Preview("Dark") {
    WorkoutHealthReadingPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutHealthReadingPreviewHost()
        .preferredColorScheme(.light)
}
#endif
