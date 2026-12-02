import DesignSystem
import SwiftUI

/// The coach's brief on an exercise: a headline, a few plain sentences,
/// and — when it's time to move forward — three option cards with an
/// Adopt button under them. The title is in the toolbar.
struct CoachAnalysisView: View {
    let headline: String
    let paragraphs: [String]
    let options: [CoachOptionItem]
    let selected: ProgressionOptionKind?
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
                            CoachOptionCard(item: option, isSelected: option.id == selected) { onSelect(option.id) }
                        }
                    }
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

    var body: some View {
        CoachAnalysisView(
            headline: "Time to load 27.5 kg.",
            paragraphs: [
                "Your top reps are going well. Go up one step; fewer reps is fine.",
                "Last time: 25 kg /side, 4 × 8, nothing missed.",
                "Pick how to get there:",
            ],
            options: CoachOptionItem.samples,
            selected: selected,
            adoptTitle: selected == adopted ? "Adopted" : "Adopt",
            canAdopt: selected != adopted,
            adoptCaption: adopted == nil ? "Changes Back Squat in every workout that has it. Logged workouts stay as they were." : "Back Squat is now 27.5 kg /side × 6 in Leg Day.",
            onSelect: { selected = $0 },
            onTapAdopt: { adopted = selected },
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
