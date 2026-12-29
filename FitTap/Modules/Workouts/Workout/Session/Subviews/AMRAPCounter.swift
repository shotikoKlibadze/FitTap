import DesignSystem
import SwiftUI

/// An AMRAP while its clock runs: the countdown, the round being done, the
/// round's moves on one line, and one very large "+1 round" button — the
/// only thing tapped for the whole block. Undo, pause and ending early sit
/// small underneath.
struct AMRAPCounter: View {
    let secondsLeft: TimeInterval
    let isPaused: Bool
    /// Rounds finished so far.
    let rounds: Int
    /// "5 Pull-Up · 10 Push-Up · 15 Squats"
    let roundLine: String
    let onAddRound: () -> Void
    let onUndo: () -> Void
    /// Pauses a running clock, resumes a paused one.
    let onTogglePause: () -> Void
    let onEndEarly: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            VStack(spacing: 2) {
                Text(Self.clock(secondsLeft))
                    .font(FTFonts.cardNumber)
                    .monospacedDigit()
                    // The last minute shows on the clock itself.
                    .foregroundStyle(clockColor)
                    .contentTransition(.numericText(countsDown: true))

                HStack(alignment: .firstTextBaseline, spacing: 6) {
                    Text("Round \(rounds + 1)")
                        .font(FTFonts.title3Bold)
                        .foregroundStyle(FTColors.textPrimary)
                        .contentTransition(.numericText())
                    Text("· \(rounds) done")
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                }

                Text(roundLine)
                    .font(FTFonts.footnote)
                    .foregroundStyle(FTColors.textPrimary)
                    .multilineTextAlignment(.center)
                    .padding(.top, 4)
            }

            Button(action: onAddRound) {
                Text("+1 round")
                    .font(FTFonts.title2Bold)
                    .foregroundStyle(FTCoreColors.offWhite)
                    .frame(maxWidth: .infinity)
                    .frame(height: Self.roundButtonHeight)
                    .background(Self.roundButtonShape.fill(FTColors.green))
                    .contentShape(Self.roundButtonShape)
            }
            .buttonStyle(.press)

            HStack(spacing: 4) {
                Button(action: onUndo) {
                    HStack(spacing: 6) {
                        FTIcons.undo
                            .font(.system(size: 13, weight: .semibold))
                        Text("Undo")
                            .font(FTFonts.subheadlineSemibold)
                    }
                    .foregroundStyle(rounds > 0 ? FTColors.textPrimary : FTColors.textSecondary)
                    .padding(.horizontal, 14)
                    .frame(height: 36)
                    .background(Capsule().fill(FTColors.secondary))
                    .contentShape(Capsule())
                }
                .buttonStyle(.press)
                .disabled(rounds == 0)

                Spacer(minLength: 0)

                Button(action: onTogglePause) {
                    HStack(spacing: 6) {
                        (isPaused ? FTIcons.play : FTIcons.pause)
                            .font(.system(size: 11, weight: .semibold))
                        Text(isPaused ? "Resume" : "Pause")
                            .font(FTFonts.subheadlineSemibold)
                    }
                    .foregroundStyle(FTColors.textSecondary)
                    .padding(.horizontal, 10)
                    .frame(height: 36)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.press)

                Button("End early", action: onEndEarly)
                    .font(FTFonts.subheadlineSemibold)
                    .foregroundStyle(FTColors.textSecondary)
                    .padding(.horizontal, 10)
                    .frame(height: 36)
                    .buttonStyle(.press)
            }
        }
        .animation(.smooth(duration: 0.25), value: rounds)
    }

    /// Tall enough to hit without looking, mid-round.
    private static let roundButtonHeight: CGFloat = 132
    private static let roundButtonShape = RoundedRectangle(cornerRadius: 28, style: .continuous)

    private var clockColor: Color {
        if isPaused { return FTColors.textSecondary }
        return secondsLeft <= 60 ? FTColors.yellow : FTColors.textPrimary
    }

    /// "12:47"
    private static func clock(_ seconds: TimeInterval) -> String {
        let total = max(Int(seconds.rounded(.up)), 0)
        return "\(total / 60):" + String(format: "%02d", total % 60)
    }
}

#if DEBUG
private struct AMRAPCounterPreviewHost: View {
    @State private var rounds = 3
    @State private var isPaused = false
    /// Flips the clock into its last minute.
    @State private var isLastMinute = false
    @State private var ended = false

    var body: some View {
        VStack(spacing: 16) {
            Toggle("Last minute", isOn: $isLastMinute)
                .font(FTFonts.body)
                .foregroundStyle(FTColors.textPrimary)
            AMRAPCounter(
                secondsLeft: isLastMinute ? 42 : 767,
                isPaused: isPaused,
                rounds: rounds,
                roundLine: AMRAPCardItem.sample.roundLine,
                onAddRound: { rounds += 1 },
                onUndo: { rounds = max(rounds - 1, 0) },
                onTogglePause: { isPaused.toggle() },
                onEndEarly: { ended.toggle() },
            )
            Text(ended ? "Ended early" : " ")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
            Spacer()
        }
        .padding(16)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    AMRAPCounterPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AMRAPCounterPreviewHost()
        .preferredColorScheme(.light)
}
#endif
