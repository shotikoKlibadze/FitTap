import DesignSystem
import SwiftUI

/// The top of a finished workout, on a wash of the workout's colour: how
/// long it took in big type, then the average and peak heart rate and the
/// active calories, then the effort as a 1–10 bar, and where the health
/// numbers came from. A health number that wasn't recorded reads "–";
/// effort and the source line are left out when there are none.
struct WorkoutHeroCard: View {
    let item: WorkoutHeroItem
    let color: Color

    private let shape = RoundedRectangle(cornerRadius: 28, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text("\(item.minutes)")
                    .font(FTFonts.largeTitleBold)
                    .foregroundStyle(FTColors.textPrimary)
                    .monospacedDigit()
                Text("min")
                    .font(FTFonts.title3)
                    .foregroundStyle(FTColors.textSecondary)
            }
            HStack(alignment: .top, spacing: 12) {
                WorkoutHeroFigure(
                    icon: FTIcons.heart,
                    label: "Avg bpm",
                    value: item.averageHeartRate.map { "\($0)" },
                    suffix: item.peakHeartRate.map { "/ \($0)" },
                    color: FTColors.redAccent,
                )
                WorkoutHeroFigure(
                    icon: FTIcons.flame,
                    label: "Active",
                    value: item.activeEnergy.map { "\($0)" },
                    suffix: "kcal",
                    color: FTColors.yellow,
                )
            }
            if let score = item.effortScore, let title = item.effortTitle {
                WorkoutEffortRow(score: score, title: title)
            }
            if let source = item.source {
                Text(source)
                    .font(FTFonts.caption)
                    .foregroundStyle(FTColors.textSecondary)
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(20)
        .background(
            LinearGradient(
                colors: [color.opacity(0.28), color.opacity(0.04)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing,
            ),
            in: shape,
        )
        .elevatedSurface(in: shape)
        .animation(.smooth(duration: 0.3), value: item)
    }
}

/// A health number: an icon and a small capitalised label over the value in
/// its colour, with a quiet suffix ("/ 164", "kcal"). Not recorded, it
/// reads "–" in grey, without the suffix.
private struct WorkoutHeroFigure: View {
    let icon: Image
    let label: String
    let value: String?
    let suffix: String?
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(spacing: 5) {
                icon
                    .font(FTFonts.caption2)
                    .foregroundStyle(color)
                Text(label)
                    .font(FTFonts.caption2Semibold)
                    .foregroundStyle(FTColors.textSecondary)
                    .textCase(.uppercase)
                    .kerning(0.8)
            }
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value ?? "–")
                    .font(FTFonts.title2Bold)
                    .foregroundStyle(value == nil ? FTColors.textSecondary : color)
                    .monospacedDigit()
                    .contentTransition(.numericText())
                if value != nil, let suffix {
                    Text(suffix)
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                        .monospacedDigit()
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// "EFFORT" and "7 / 10 · Hard" over ten segments: the first `score` lit,
/// green up to 3, yellow up to 6, red from 7, the rest dim.
private struct WorkoutEffortRow: View {
    let score: Int
    let title: String

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                Text("Effort")
                    .font(FTFonts.caption2Semibold)
                    .foregroundStyle(FTColors.textSecondary)
                    .textCase(.uppercase)
                    .kerning(0.8)
                Spacer(minLength: 8)
                Text("\(score) / 10 · \(title)")
                    .font(FTFonts.subheadlineSemibold)
                    .foregroundStyle(color(of: score))
                    .monospacedDigit()
            }
            HStack(spacing: 4) {
                ForEach(1...10, id: \.self) { segment in
                    Capsule()
                        .fill(segment <= score ? color(of: segment) : FTColors.surfaceSecondary)
                        .frame(height: 6)
                }
            }
        }
        .accessibilityElement(children: .combine)
    }

    private func color(of step: Int) -> Color {
        switch step {
        case ...3: FTColors.greenAccent
        case 4...6: FTColors.yellow
        default: FTColors.redAccent
        }
    }
}

#if DEBUG
private struct WorkoutHeroCardPreviewHost: View {
    @State private var hasWatch = true

    var body: some View {
        VStack(spacing: 16) {
            WorkoutHeroCard(item: hasWatch ? .sample : .timeOnly, color: .pink)
            PillButton(title: hasWatch ? "No Watch" : "With Watch", style: .secondary, size: .compact) {
                hasWatch.toggle()
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    WorkoutHeroCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    WorkoutHeroCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
