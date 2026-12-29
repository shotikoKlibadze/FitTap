import DesignSystem
import SwiftUI

/// Settling an AMRAP's result: the rounds between a − and a +, and a
/// button that confirms them. Shown when the clock runs out, when the block
/// is ended early, and when it's logged without the timer.
struct AMRAPRoundsStepper: View {
    let rounds: Int
    /// +1 or −1.
    let onStep: (Int) -> Void
    let onConfirm: () -> Void

    var body: some View {
        VStack(spacing: 16) {
            HStack(spacing: 28) {
                stepButton(FTIcons.minus, label: "One round fewer", isEnabled: rounds > 0) { onStep(-1) }

                VStack(spacing: 0) {
                    Text("\(rounds)")
                        .font(FTFonts.cardNumber)
                        .monospacedDigit()
                        .foregroundStyle(FTColors.textPrimary)
                        .contentTransition(.numericText())
                    Text(rounds == 1 ? "round" : "rounds")
                        .font(FTFonts.headline)
                        .foregroundStyle(FTColors.textPrimary)
                }
                .frame(minWidth: 96)

                stepButton(FTIcons.plus, label: "One round more", isEnabled: true) { onStep(1) }
            }

            PillButton(title: rounds == 1 ? "Confirm 1 round" : "Confirm \(rounds) rounds", action: onConfirm)
        }
        .animation(.smooth(duration: 0.25), value: rounds)
    }

    private func stepButton(_ icon: Image, label: String, isEnabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            icon
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(isEnabled ? FTColors.textPrimary : FTColors.textSecondary)
                .frame(width: 52, height: 52)
                .background(Circle().fill(FTColors.secondary))
                .contentShape(Circle())
        }
        .buttonStyle(.press)
        .disabled(!isEnabled)
        .accessibilityLabel(label)
    }
}

#if DEBUG
private struct AMRAPRoundsStepperPreviewHost: View {
    @State private var rounds = 8
    @State private var confirmed: Int?

    var body: some View {
        VStack(spacing: 16) {
            AMRAPRoundsStepper(
                rounds: rounds,
                onStep: { rounds = max(rounds + $0, 0) },
                onConfirm: { confirmed = rounds },
            )
            Text(confirmed.map { "Confirmed \($0)" } ?? " ")
                .font(FTFonts.footnote)
                .foregroundStyle(FTColors.textSecondary)
            Spacer()
        }
        .padding(16)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    AMRAPRoundsStepperPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AMRAPRoundsStepperPreviewHost()
        .preferredColorScheme(.light)
}
#endif
