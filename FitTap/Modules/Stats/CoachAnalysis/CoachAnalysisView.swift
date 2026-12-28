import DesignSystem
import SwiftUI

/// The coach's brief on an exercise: a headline, a few plain sentences,
/// then the option cards to pick from: up to three from the coach, and a
/// Custom card for the user's own reps and weight. Under them, one button that
/// follows the picked card: "Adopt …" when the card is a change, with a
/// quiet "Leave as is" beneath it as the way out; or just "Leave as is"
/// when the card is what the user does already. The title is in the
/// toolbar.
///
/// While `isLoading` is true none of that shows: only five loading dots in
/// the middle of the screen, until there is something to read.
struct CoachAnalysisView: View {
    /// True while the brief is on its way and nothing of it can be shown.
    let isLoading: Bool
    let headline: String
    let paragraphs: [String]
    let options: [CoachOptionItem]
    /// The id of the picked card.
    let selected: String?
    /// Whether the button under the cards shows: once there are cards.
    let showsAdopt: Bool
    /// "Adopt Step up", or "Leave as is" when the picked card is no change.
    let adoptTitle: String
    /// True when the picked card is a change: the button adopts it. False
    /// when it isn't: the button leaves things as they are.
    let canAdopt: Bool
    /// True for the moment after Adopt is tapped: the button shows a
    /// spinner and nothing else on the screen takes taps.
    let isAdopting: Bool
    let adoptCaption: String
    let onSelect: (String) -> Void
    /// A value button on the Custom card was tapped.
    let onTapCustomField: (CoachOptionField.Kind) -> Void
    let onTapAdopt: () -> Void
    let onTapLeaveAsIs: () -> Void

    var body: some View {
        ZStack {
            if isLoading {
                LoadingDots()
                    .transition(.opacity)
            } else {
                content
                    .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(FTColors.background)
        .animation(.smooth(duration: 0.3), value: isLoading)
    }

    private var content: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(headline)
                    .font(FTFonts.largeTitleBold)
                    .foregroundStyle(FTColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                // Identified by position, not by text: a paragraph that is
                // still being written stays the same view while it grows.
                ForEach(Array(paragraphs.enumerated()), id: \.offset) { _, paragraph in
                    // The coach's words wear the AI gold.
                    Text(paragraph)
                        .font(FTFonts.body)
                        .foregroundStyle(FTColors.aiGold)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !options.isEmpty {
                    VStack(spacing: 12) {
                        ForEach(options) { option in
                            CoachOptionCard(
                                item: option,
                                isSelected: option.id == selected,
                                onTap: { onSelect(option.id) },
                                onTapField: onTapCustomField,
                            )
                            .transition(.opacity)
                        }
                    }
                }
                if showsAdopt {
                    VStack(spacing: 8) {
                        PillButton(
                            title: adoptTitle,
                            style: canAdopt ? .primary : .secondary,
                            isLoading: isAdopting,
                            action: canAdopt ? onTapAdopt : onTapLeaveAsIs,
                        )
                        Text(adoptCaption)
                            .font(FTFonts.footnote)
                            .foregroundStyle(FTColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .contentTransition(.opacity)
                        if canAdopt {
                            TextButton(title: "Leave as is", style: .quiet, action: onTapLeaveAsIs)
                                .transition(.opacity)
                        }
                    }
                    .padding(.top, 4)
                    .transition(.opacity)
                }
            }
            // Full width even with no cards to stretch it: text alone would
            // leave the column only as wide as its longest line, centred.
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.smooth(duration: 0.25), value: adoptCaption)
            .animation(.smooth(duration: 0.25), value: canAdopt)
            // Cards fade in one by one and grow as they fill in, then the
            // button under them.
            .animation(.smooth(duration: 0.4), value: options)
            .animation(.smooth(duration: 0.4), value: showsAdopt)
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        .allowsHitTesting(!isAdopting)
    }
}

#if DEBUG
private struct CoachAnalysisViewPreviewHost: View {
    /// "A" is what the user does already, so the button reads "Leave as
    /// is" while it's picked. Pick B or C and it turns into "Adopt …" with
    /// "Leave as is" under it; adopting makes that card the current one.
    @State private var selected = "A"
    @State private var current = "A"
    /// How far the brief has come: 0 loading, 1 text, then one card more
    /// per step, then the button. "Leave as is" starts it over.
    @State private var step = 0

    private let analysis = "Your load has risen from 17.5 kg to 21.25 kg per side over 6 weeks, up 3.75 kg, which is good progress. At 20 kg, two sessions had missed sets before every set was finished at a medium effort. Your latest session finished all 4 sets of 8, but it felt hard."

    var body: some View {
        CoachAnalysisView(
            isLoading: step == 0,
            headline: "Pick your path",
            paragraphs: [analysis],
            options: Array((CoachOptionItem.modelSamples + [CoachOptionItem.customSample]).prefix(max(0, step - 1))),
            selected: selected,
            showsAdopt: step >= 6,
            adoptTitle: selected == current
                ? "Leave as is"
                : "Adopt \((CoachOptionItem.modelSamples + [CoachOptionItem.customSample]).first { $0.id == selected }?.title ?? "")",
            canAdopt: selected != current,
            isAdopting: false,
            adoptCaption: selected == current
                ? "That's what you do now, so there's nothing to change."
                : "Changes Bench Press in every workout that has it. Logged workouts stay as they were.",
            onSelect: { selected = $0 },
            onTapCustomField: { _ in selected = "D" },
            onTapAdopt: { current = selected },
            onTapLeaveAsIs: {
                selected = "A"
                current = "A"
                step = 0
            },
        )
        .safeAreaInset(edge: .bottom) {
            if step < 6 {
                PillButton(title: "Next step of the reveal", style: .secondary, size: .compact) { step += 1 }
                    .padding(.horizontal, 16)
            }
        }
    }
}

#Preview("Dark") {
    CoachAnalysisViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    CoachAnalysisViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
