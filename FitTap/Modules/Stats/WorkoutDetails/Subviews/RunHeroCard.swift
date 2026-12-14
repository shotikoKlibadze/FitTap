import DesignSystem
import SwiftUI

/// The top of a finished run: the distance large (or the time, when
/// nothing measured a distance), then its time, average and top heart rate
/// and active calories in a row, and the effort as ten segments when it
/// was rated. A faint wash of the workout's colour from the top corner.
struct RunHeroCard: View {
    let item: RunDetailsItem
    let color: Color

    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(item.headline)
                    .font(FTFonts.heroNumber)
                    .foregroundStyle(FTColors.textPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Text(item.headlineUnit)
                    .font(FTFonts.title3)
                    .foregroundStyle(FTColors.textSecondary)
            }
            HStack(alignment: .top, spacing: 12) {
                RunHeroStat(label: "Time", value: item.time)
                if let average = item.averageHeartRate {
                    RunHeroStat(
                        label: "Avg bpm",
                        value: average,
                        valueColor: FTColors.redAccent,
                        detail: item.maxHeartRate.map { "/ \($0)" },
                    )
                }
                if let energy = item.activeEnergy {
                    RunHeroStat(label: "Active", value: energy, valueColor: FTColors.yellow, detail: "kcal")
                }
            }
            if let effort = item.effort {
                RunEffortBar(effort: effort)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(18)
        .background {
            LinearGradient(
                colors: [color.opacity(0.2), color.opacity(0)],
                startPoint: .topLeading,
                endPoint: .center,
            )
        }
        .clipShape(shape)
        .elevatedSurface(in: shape)
    }
}

/// A small caps label over a number, with an optional quieter detail.
private struct RunHeroStat: View {
    let label: String
    let value: String
    var valueColor: Color = FTColors.textPrimary
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label.uppercased())
                .font(FTFonts.caption2Semibold)
                .tracking(0.6)
                .foregroundStyle(FTColors.textSecondary)
            HStack(alignment: .firstTextBaseline, spacing: 4) {
                Text(value)
                    .font(FTFonts.title2Bold)
                    .foregroundStyle(valueColor)
                if let detail {
                    Text(detail)
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                }
            }
            .monospacedDigit()
            .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

/// "Effort 8 / 10 · Hard" over ten segments: the first ones filled cool to
/// hot up to the score, the rest faint.
private struct RunEffortBar: View {
    let effort: Effort

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("EFFORT")
                    .font(FTFonts.caption2Semibold)
                    .tracking(0.6)
                    .foregroundStyle(FTColors.textSecondary)
                Spacer(minLength: 8)
                Text("\(effort.score) / 10 · \(effort.title)")
                    .font(FTFonts.footnoteSemibold)
                    .foregroundStyle(effort.color)
            }
            HStack(spacing: 4) {
                ForEach(1...10, id: \.self) { segment in
                    Capsule()
                        .fill(segment <= effort.score ? color(of: segment) : FTColors.textSecondaryPlaceholder)
                        .frame(height: 5)
                }
            }
            Text("Your rating")
                .font(FTFonts.caption)
                .foregroundStyle(FTColors.textSecondary)
        }
        .accessibilityElement(children: .combine)
    }

    /// Green for 1–3, gold for 4–6, red from 7.
    private func color(of segment: Int) -> Color {
        switch segment {
        case ...3: Effort.easy.color
        case ...6: Effort.medium.color
        default: Effort.hard.color
        }
    }
}

#if DEBUG
private struct RunHeroCardPreviewHost: View {
    /// Tap to switch between a run with a Watch and a sparring session.
    @State private var isRun = true

    var body: some View {
        RunHeroCard(item: isRun ? .sample : .sparring, color: .green)
            .onTapGesture { isRun.toggle() }
            .padding(16)
            .frame(maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    RunHeroCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    RunHeroCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
