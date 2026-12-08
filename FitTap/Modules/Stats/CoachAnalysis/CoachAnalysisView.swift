import DesignSystem
import SwiftUI

/// The coach's brief on an exercise: a headline, a few plain sentences,
/// then up to three option cards to pick from. Under them, one button that
/// follows the picked card: "Adopt …" when the card is a change, with a
/// quiet "Leave as is" beneath it as the way out; or just "Leave as is"
/// when the card is what the user does already. The title is in the
/// toolbar.
struct CoachAnalysisView: View {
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
    let adoptCaption: String
    let onSelect: (String) -> Void
    let onTapAdopt: () -> Void
    let onTapLeaveAsIs: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(headline)
                    .font(FTFonts.largeTitleBold)
                    .foregroundStyle(FTColors.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(paragraphs, id: \.self) { paragraph in
                    Text(paragraph)
                        .font(FTFonts.body)
                        .foregroundStyle(FTColors.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                if !options.isEmpty {
                    VStack(spacing: 12) {
                        ForEach(options) { option in
                            CoachOptionCard(item: option, isSelected: option.id == selected) { onSelect(option.id) }
                        }
                    }
                }
                if showsAdopt {
                    VStack(spacing: 8) {
                        PillButton(
                            title: adoptTitle,
                            style: canAdopt ? .primary : .secondary,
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
                }
            }
            // Full width even with no cards to stretch it: text alone would
            // leave the column only as wide as its longest line, centred.
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.smooth(duration: 0.25), value: adoptCaption)
            .animation(.smooth(duration: 0.25), value: canAdopt)
            // Cards arrive one by one while the model is writing.
            .animation(.smooth(duration: 0.25), value: options)
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        .background(FTColors.background)
    }
}

#if DEBUG
private struct CoachAnalysisViewPreviewHost: View {
    /// "A" is what the user does already, so the button reads "Leave as
    /// is" while it's picked. Pick B or C and it turns into "Adopt …" with
    /// "Leave as is" under it; adopting makes that card the current one.
    /// "Leave as is" resets the preview.
    @State private var selected = "A"
    @State private var current = "A"

    var body: some View {
        CoachAnalysisView(
            headline: "Pick your path",
            paragraphs: ["Your load has risen from 17.5 kg to 21.25 kg per side over 6 weeks, up 3.75 kg, which is good progress. At 20 kg, two sessions had missed sets before every set was finished at a medium effort. Your latest session finished all 4 sets of 8, but it felt hard."],
            options: CoachOptionItem.modelSamples,
            selected: selected,
            showsAdopt: true,
            adoptTitle: selected == current
                ? "Leave as is"
                : "Adopt \(CoachOptionItem.modelSamples.first { $0.id == selected }?.title ?? "")",
            canAdopt: selected != current,
            adoptCaption: selected == current
                ? "That's what you do now, so there's nothing to change."
                : "Changes Bench Press in every workout that has it. Logged workouts stay as they were.",
            onSelect: { selected = $0 },
            onTapAdopt: { current = selected },
            onTapLeaveAsIs: {
                selected = "A"
                current = "A"
            },
        )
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
