import DesignSystem
import SwiftUI

/// One exercise's progression: a gold Coach Analysis button when the coach
/// has something to say (it opens the coach's brief), a chart of its recent
/// sessions with its personal best under it, then "Recent Sessions": one
/// small card per session, newest first, six at a time. The exercise's
/// name is the toolbar title.
struct ExerciseProgressView: View {
    /// Whether the Coach Analysis button shows.
    let showsCoachAnalysis: Bool
    let personalBest: PersonalBestItem?
    /// The newest sessions as chart bars, oldest first.
    let chartBars: [SessionBar]
    let sessions: [ExerciseSessionItem]
    let onTapCoachAnalysis: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                if showsCoachAnalysis {
                    AIPillButton(title: "Coach Analysis", action: onTapCoachAnalysis)
                        .padding(.bottom, 4)
                }
                if !chartBars.isEmpty {
                    ProgressChartCard(bars: chartBars, personalBest: personalBest)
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
    /// Tap the Coach Analysis button to hide it; tap the toggle under the
    /// content to bring it back.
    @State private var showsCoachAnalysis = true

    var body: some View {
        ExerciseProgressView(
            showsCoachAnalysis: showsCoachAnalysis,
            personalBest: .sample,
            chartBars: SessionBar.samples,
            sessions: ExerciseSessionItem.samples,
            onTapCoachAnalysis: { showsCoachAnalysis = false },
        )
        .safeAreaInset(edge: .bottom) {
            PillButton(title: "Show the button", style: .secondary, size: .compact) { showsCoachAnalysis = true }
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
