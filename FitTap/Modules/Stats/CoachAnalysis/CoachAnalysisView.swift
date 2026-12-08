import DesignSystem
import SwiftUI

/// The coach's brief on an exercise: a headline, a few plain sentences,
/// then up to three option cards. Swift's own options can be picked and
/// have an Adopt button under them; the cloud model's choices are cards to
/// read. The title is in the toolbar.
struct CoachAnalysisView: View {
    let headline: String
    let paragraphs: [String]
    let options: [CoachOptionItem]
    let selected: ProgressionOptionKind?
    /// Whether the Adopt button shows: only under Swift's own options.
    let showsAdopt: Bool
    let adoptTitle: String
    let canAdopt: Bool
    let adoptCaption: String
    let onSelect: (ProgressionOptionKind) -> Void
    let onTapAdopt: () -> Void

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
                            CoachOptionCard(
                                item: option,
                                isSelected: option.kind != nil && option.kind == selected,
                                onTap: option.kind.map { kind in { onSelect(kind) } },
                            )
                        }
                    }
                }
                if showsAdopt {
                    VStack(spacing: 8) {
                        PillButton(title: adoptTitle, disabled: !canAdopt, action: onTapAdopt)
                        Text(adoptCaption)
                            .font(FTFonts.footnote)
                            .foregroundStyle(FTColors.textSecondary)
                            .multilineTextAlignment(.center)
                            .fixedSize(horizontal: false, vertical: true)
                            .contentTransition(.opacity)
                    }
                    .padding(.top, 4)
                }
            }
            // Full width even with no cards to stretch it: text alone would
            // leave the column only as wide as its longest line, centred.
            .frame(maxWidth: .infinity, alignment: .leading)
            .animation(.smooth(duration: 0.25), value: adoptCaption)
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
    @State private var selected: ProgressionOptionKind? = .loadJump
    @State private var adopted: ProgressionOptionKind?
    /// Adopt switches to the model-written brief; back in the toolbar of
    /// a real screen isn't here, so re-run the preview to start over.
    @State private var showsModelBrief = false

    var body: some View {
        if showsModelBrief {
            CoachAnalysisView(
                headline: "Pick your path",
                paragraphs: ["Your load has risen from 17.5 kg to 21.25 kg per side over 6 weeks, up 3.75 kg, which is good progress. At 20 kg, two sessions had missed sets before every set was finished at a medium effort. Your latest session finished all 4 sets of 8, but it felt hard."],
                options: CoachOptionItem.modelSamples,
                selected: nil,
                showsAdopt: false,
                adoptTitle: "",
                canAdopt: false,
                adoptCaption: "",
                onSelect: { _ in },
                onTapAdopt: {},
            )
        } else {
            CoachAnalysisView(
                headline: "Time to load 27.5 kg.",
                paragraphs: [
                    "Your top reps are going well. Go up one step; fewer reps is fine.",
                    "Last time: 25 kg /side, 4 × 8, nothing missed.",
                    "Pick how to get there:",
                ],
                options: CoachOptionItem.samples,
                selected: selected,
                showsAdopt: true,
                adoptTitle: selected == adopted ? "Show the model's brief" : "Adopt",
                canAdopt: true,
                adoptCaption: adopted == nil ? "Changes Back Squat in every workout that has it. Logged workouts stay as they were." : "Adopted. Tap again to see the brief as the cloud model writes it.",
                onSelect: { selected = $0 },
                onTapAdopt: {
                    if selected == adopted { showsModelBrief = true } else { adopted = selected }
                },
            )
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
