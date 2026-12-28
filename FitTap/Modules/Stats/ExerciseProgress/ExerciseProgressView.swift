import DesignSystem
import SwiftUI

/// One exercise's progression: its personal best on a green-washed card,
/// closed by a Coach row once there are enough sessions to analyse (it
/// opens the coach's brief); a "Progression" card with its recent sessions
/// as bars, and under it a card to change the reps and weight; then "Recent Sessions": one small card per session, newest
/// first, six at a time, each with a rail in the colour of how it felt.
/// The exercise's name is the toolbar title.
struct ExerciseProgressView: View {
    /// Whether the Coach row shows.
    let showsCoachAnalysis: Bool
    /// Whether the AI behind it can answer; false crosses out its mark.
    let isCoachAvailable: Bool
    let personalBest: PersonalBestItem?
    /// The newest sessions as chart bars, oldest first.
    let chartBars: [SessionBar]
    let sessions: [ExerciseSessionItem]
    /// The reps and weight card; nil hides it.
    let planCard: PlanCardItem?
    let onTapCoachAnalysis: () -> Void
    let onTapPlanReps: () -> Void
    let onTapPlanWeight: () -> Void
    let onTapAdopt: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                if let personalBest {
                    PersonalBestCard(
                        item: personalBest,
                        showsCoach: showsCoachAnalysis,
                        isCoachAvailable: isCoachAvailable,
                        onTapCoach: onTapCoachAnalysis,
                    )
                }
                if !chartBars.isEmpty {
                    ProgressChartCard(bars: chartBars)
                        .padding(.top, 4)
                }
                if let planCard {
                    PlanCard(item: planCard, onTapReps: onTapPlanReps, onTapWeight: onTapPlanWeight, onTapAdopt: onTapAdopt)
                }
                if !sessions.isEmpty {
                    SectionHeader(title: "Recent Sessions")
                        .frame(minHeight: 30)
                        .padding(.top, chartBars.isEmpty ? 0 : 8)
                    RecentSessionsList(items: sessions)
                }
            }
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .contentMargins(.bottom, 32, for: .scrollContent)
        .scrollIndicators(.hidden)
        .background(FTColors.background)
    }
}

#if DEBUG
private struct ExerciseProgressViewPreviewHost: View {
    /// Tap the Coach row to hide it; tap the button under the content to
    /// bring it back.
    @State private var showsCoachAnalysis = true
    @State private var reps = 8

    var body: some View {
        ExerciseProgressView(
            showsCoachAnalysis: showsCoachAnalysis,
            isCoachAvailable: true,
            personalBest: .sample,
            chartBars: SessionBar.samples,
            sessions: ExerciseSessionItem.samples,
            planCard: .sample(reps: reps),
            onTapCoachAnalysis: { showsCoachAnalysis = false },
            onTapPlanReps: { reps = reps % 15 + 1 },
            onTapPlanWeight: {},
            onTapAdopt: { reps = 8 },
        )
        .safeAreaInset(edge: .bottom) {
            PillButton(title: "Show the Coach row", style: .secondary, size: .compact) { showsCoachAnalysis = true }
                .padding(.horizontal, 16)
        }
    }
}

#Preview("Dark") {
    ExerciseProgressViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    ExerciseProgressViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
