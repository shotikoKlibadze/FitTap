import DesignSystem
import NavigatorUI
import SwiftUI

/// The Stats tab. Like every tab root, its title is the navigation bar's
/// large title, which shrinks into the bar as the sections scroll; the
/// shrunk bar wears the app toolbar's look (no material, no hairline, no
/// scroll blur).
struct StatsScreen: View {
    @State private var screenModel = StatsScreenModel()

    var body: some View {
        StatsView(
            suggestion: screenModel.suggestion,
            calendarMonths: screenModel.calendarMonths,
            currentMonthID: screenModel.currentMonthID,
            progressionItems: screenModel.progressionItems,
            cardioWeekMinutes: screenModel.cardioWeekMinutes,
            cardioMonthMinutes: screenModel.cardioMonthMinutes,
            balanceItems: screenModel.balanceItems,
            onTapSuggestionsSeeAll: screenModel.didTapSuggestionsSeeAll,
            onTapSuggestion: { screenModel.didTapSuggestion(id: $0) },
            onTapCalendarSeeAll: screenModel.didTapCalendarSeeAll,
            onTapCalendarMonth: screenModel.didTapCalendarMonth,
            onTapProgressionSeeAll: screenModel.didTapProgressionSeeAll,
            onTapProgression: { screenModel.didTapProgression(id: $0) },
            onTapBalance: { screenModel.didTapBalance(id: $0) },
        )
        .navigate(to: $screenModel.destination)
        .navigationTitle("Statistics")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .scrollEdgeEffectHidden(true, for: .top)
        // Recount on first show and whenever a session is saved.
        .task(id: screenModel.dataRevision) {
            screenModel.reload()
        }
    }
}
