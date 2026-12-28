import SwiftUI

/// An exercise's recent sessions as bars, oldest on the left: how tall a
/// bar is says how heavy (or long, or many) that session was, and its
/// colour says how it went: solid green when every set was finished,
/// hollow red when one failed. The scale's numbers run down the right
/// side; nothing sits under the bars. With `showsReps` on, each bar has
/// its session's reps written above it, red for a failed one. The legend
/// is `SessionBarLegend`, placed by the caller.
///
/// It shows at most the newest fourteen bars and never scrolls: the point
/// is the trend at a glance, and a list of every session lives elsewhere.
/// How it lays them out depends on how many there are:
///
/// - Up to seven: wide bars in seven fixed places, filled from the left.
///   Three sessions are three wide bars and empty room to their right,
///   not three bars stretched across the card.
/// - Eight to fourteen: the bars share the width and get thinner.
///
/// The scale is `SessionBarScale`: it starts a step under the smallest
/// bar, not at zero, so small changes are easy to see.
public struct SessionBarChart: View {
    /// The most bars ever drawn; older ones are left out.
    public static let maximumBars = 14

    let bars: [SessionBar]
    let showsReps: Bool
    let valueLabel: (Double) -> String

    /// Measured once the chart is on screen; the bars and the grid are
    /// placed from it.
    @State private var width: CGFloat = 0

    /// - Parameters:
    ///   - bars: the sessions, oldest first. Only the newest fourteen show.
    ///   - showsReps: write each bar's reps above it.
    ///   - valueLabel: how a number on the scale is written. The default
    ///     drops a trailing ".0": 20, 22.5.
    public init(
        bars: [SessionBar],
        showsReps: Bool = false,
        valueLabel: @escaping (Double) -> String = { $0.formatted(.number.precision(.fractionLength(0...1))) },
    ) {
        self.bars = bars
        self.showsReps = showsReps
        self.valueLabel = valueLabel
    }

    /// Bars up to this count keep the wide layout.
    private let wideSlots = 7
    private let plotHeight: CGFloat = 132
    /// Room above the top grid line and below the bottom one, so their
    /// numbers aren't cut in half.
    private let plotInset: CGFloat = 8
    private let axisWidth: CGFloat = 34
    private let axisGap: CGFloat = 8
    /// Room above the plot for the tallest bar's reps, kept whether or not
    /// they show, so turning them on doesn't move the chart.
    private let repsRoom: CGFloat = 16

    private var shown: [SessionBar] {
        Array(bars.suffix(Self.maximumBars))
    }

    private var scale: SessionBarScale {
        SessionBarScale(values: shown.map(\.value))
    }

    /// The width one bar's place gets: the room left of the scale's
    /// numbers, split into seven places or, past seven bars, one per bar.
    private var slotWidth: CGFloat {
        let slots = max(shown.count, wideSlots)
        return max(0, (width - axisWidth - axisGap) / CGFloat(slots))
    }

    public var body: some View {
        ZStack(alignment: .bottomLeading) {
                SessionBarChartGrid(
                    scale: scale,
                    valueLabel: valueLabel,
                    width: width,
                    height: plotHeight,
                    inset: plotInset,
                    axisWidth: axisWidth,
                    axisGap: axisGap,
                )
                HStack(alignment: .bottom, spacing: 0) {
                    ForEach(shown) { bar in
                        SessionBarChartBar(
                            bar: bar,
                            height: max(4, scale.share(of: bar.value) * (plotHeight - plotInset * 2)),
                            valueText: valueLabel(bar.value),
                            showsReps: showsReps,
                        )
                        .frame(width: slotWidth)
                    }
                }
                .padding(.bottom, plotInset)
        }
        .frame(height: plotHeight)
        .padding(.top, repsRoom)
        .frame(maxWidth: .infinity, alignment: .leading)
        .onGeometryChange(for: CGFloat.self) { proxy in
            proxy.size.width
        } action: { newWidth in
            width = newWidth
        }
    }
}

/// The grid behind the bars: one faint line per number on the scale, with
/// the number at its right end.
private struct SessionBarChartGrid: View {
    let scale: SessionBarScale
    let valueLabel: (Double) -> String
    let width: CGFloat
    let height: CGFloat
    let inset: CGFloat
    let axisWidth: CGFloat
    let axisGap: CGFloat

    var body: some View {
        ZStack {
            ForEach(scale.ticks, id: \.self) { tick in
                HStack(spacing: axisGap) {
                    Rectangle()
                        .fill(FTColors.divider)
                        .frame(height: 1)
                    Text(valueLabel(tick))
                        .font(FTFonts.caption2)
                        .foregroundStyle(FTColors.textSecondary)
                        .monospacedDigit()
                        .frame(width: axisWidth, alignment: .leading)
                }
                .position(
                    x: width / 2,
                    y: inset + (1 - scale.share(of: tick)) * (height - inset * 2),
                )
            }
        }
        .frame(width: width, height: height)
        .accessibilityHidden(true)
    }
}

/// One bar in its place, standing on the bottom grid line, with its reps
/// above it when they show. It is at most 28 pt wide and leaves a little
/// room each side, so neighbours never touch however thin the places get.
private struct SessionBarChartBar: View {
    let bar: SessionBar
    let height: CGFloat
    let valueText: String
    let showsReps: Bool

    private var kindText: String {
        switch bar.kind {
        case .clean: "clean"
        case .failed: "failed a set"
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            if showsReps, let reps = bar.reps {
                Text("\(reps)")
                    .font(FTFonts.captionBold)
                    .foregroundStyle(bar.kind == .failed ? FTColors.redAccent : FTColors.textPrimary)
                    .monospacedDigit()
                    .lineLimit(1)
                    .fixedSize()
                    .transition(.opacity)
            }
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(SessionBarSwatch.fill(for: bar.kind))
                .strokeBorder(SessionBarSwatch.outline(for: bar.kind), lineWidth: 1.5)
                .frame(maxWidth: 28)
                .frame(height: height)
        }
        .padding(.horizontal, 3)
        .accessibilityElement()
        .accessibilityLabel(accessibilityText)
    }

    private var accessibilityText: String {
        guard let reps = bar.reps else { return "\(bar.label), \(valueText), \(kindText)" }
        return "\(bar.label), \(valueText), \(reps) reps, \(kindText)"
    }
}

#if DEBUG
private struct SessionBarChartPreviewHost: View {
    /// Tap the chart to step through 1, 3, 7 and 14 sessions.
    @State private var step = 3
    @State private var showsReps = true

    private let counts = [1, 3, 7, 14]

    var body: some View {
        VStack(spacing: 16) {
            Toggle("Reps", isOn: $showsReps.animation(.smooth(duration: 0.25)))
            SessionBarChart(bars: Array(SessionBar.samples.suffix(counts[step % counts.count])), showsReps: showsReps)
                .padding(16)
                .elevatedSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
                .contentShape(Rectangle())
                .onTapGesture { step += 1 }
            Text("\(counts[step % counts.count]) sessions — tap the chart for the next count")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
        }
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    SessionBarChartPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionBarChartPreviewHost()
        .preferredColorScheme(.light)
}
#endif
