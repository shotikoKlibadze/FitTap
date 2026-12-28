import DesignSystem
import SwiftUI

/// The exercise's recent sessions as a bar chart on a card of its own,
/// titled "Progression" with a Reps switch on the right: on, each bar has
/// its session's reps written above it. How tall a bar is says how heavy
/// the session was, its colour whether it went clean; the legend sits
/// under the chart. The personal best lives in its own card above, so no
/// bar is singled out for it. A hold's sessions have no reps, so the
/// switch isn't offered for one.
struct ProgressChartCard: View {
    let bars: [SessionBar]

    /// Pure display choice, so the card keeps it itself.
    @State private var showsReps = false

    private var hasReps: Bool {
        bars.contains { $0.reps != nil }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 8) {
                Text("Progression")
                    .font(FTFonts.headline)
                    .foregroundStyle(FTColors.textPrimary)
                Spacer(minLength: 8)
                if hasReps {
                    Toggle(isOn: $showsReps.animation(.smooth(duration: 0.25))) {
                        Text("Reps")
                            .font(FTFonts.subheadlineSemibold)
                            .foregroundStyle(FTColors.textPrimary)
                    }
                    .fixedSize()
                    .tint(FTColors.greenAccent)
                }
            }
            SessionBarChart(bars: bars, showsReps: showsReps && hasReps)
            SessionBarLegend()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .elevatedSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }
}

#if DEBUG
private struct ProgressChartCardPreviewHost: View {
    /// Tap the card to step through 1, 3, 7 and 14 sessions.
    @State private var step = 3

    private let counts = [1, 3, 7, 14]

    var body: some View {
        ProgressChartCard(bars: Array(SessionBar.samples.suffix(counts[step % counts.count])))
            .contentShape(Rectangle())
            .onTapGesture { step += 1 }
            .padding(16)
            .frame(maxHeight: .infinity)
            .background(FTColors.background)
    }
}

#Preview("Dark") {
    ProgressChartCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ProgressChartCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
