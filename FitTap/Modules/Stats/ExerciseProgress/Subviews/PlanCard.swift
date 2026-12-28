import DesignSystem
import SwiftUI

/// Under the Progression chart: a card to change the reps and weight the
/// exercise is done at. Collapsed, it reads "Reps & weight · 8 × 20 kg
/// /side"; tapped, it opens to two buttons for the reps and the weight,
/// which open a picker, and an Adopt button with a line under it. It
/// always starts collapsed.
struct PlanCard: View {
    let item: PlanCardItem
    let onTapReps: () -> Void
    let onTapWeight: () -> Void
    let onTapAdopt: () -> Void

    /// Pure display state; every visit starts collapsed.
    @State private var isExpanded = false

    private let shape = RoundedRectangle(cornerRadius: 24, style: .continuous)

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: toggle) {
                HStack(spacing: 8) {
                    Text("Reps & weight")
                        .font(FTFonts.headline)
                        .foregroundStyle(FTColors.textPrimary)
                    Spacer(minLength: 8)
                    Text(item.current)
                        .font(FTFonts.subheadlineSemibold)
                        .foregroundStyle(FTColors.textSecondary)
                        .monospacedDigit()
                    FTIcons.chevronDown
                        .font(FTFonts.footnoteSemibold)
                        .foregroundStyle(FTColors.textSecondary)
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                }
                .padding(16)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)

            if isExpanded {
                VStack(spacing: 12) {
                    HStack(spacing: 8) {
                        PillButton(title: item.reps, style: .secondary, size: .compact, action: onTapReps)
                        PillButton(title: item.weight, style: .secondary, size: .compact, action: onTapWeight)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    PillButton(
                        title: item.adoptTitle,
                        style: item.canAdopt ? .primary : .secondary,
                        disabled: !item.canAdopt,
                        isLoading: item.isAdopting,
                        action: onTapAdopt,
                    )
                    Text(item.caption)
                        .font(FTFonts.footnote)
                        .foregroundStyle(FTColors.textSecondary)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .contentTransition(.opacity)
                }
                .padding([.horizontal, .bottom], 16)
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .clipShape(shape)
        .elevatedSurface(in: shape)
        .animation(.smooth(duration: 0.25), value: item)
        .allowsHitTesting(!item.isAdopting)
    }

    private func toggle() {
        let curve: Animation = isExpanded ? .smooth(duration: 0.3) : .bouncy(duration: 0.4, extraBounce: 0.05)
        withAnimation(curve) { isExpanded.toggle() }
    }
}

#if DEBUG
private struct PlanCardPreviewHost: View {
    /// Tap the reps or weight to step them up; Adopt makes them current.
    @State private var reps = 8
    @State private var weight = 20.0

    var body: some View {
        PlanCard(
            item: .sample(reps: reps, weight: weight),
            onTapReps: { reps = reps % 15 + 1 },
            onTapWeight: { weight += 2.5 },
            onTapAdopt: { reps = 8; weight = 20 },
        )
        .padding(16)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    PlanCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    PlanCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
