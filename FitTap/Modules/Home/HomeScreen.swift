import DesignSystem
import NavigatorUI
import SwiftUI

/// The Home tab. Its large navigation title is the week on the strip
/// ("This Week", "Last Week"…), so swiping weeks changes it; "Today" sits
/// at the right of the bar while another week shows. The shrunk bar wears
/// the app toolbar's look: no material, no hairline, no scroll blur.
struct HomeScreen: View {
    @State private var screenModel = HomeScreenModel()

    var body: some View {
        HomeView(
            weeks: screenModel.weeks,
            currentWeek: $screenModel.currentWeek,
            selectedDay: $screenModel.selectedDay,
            dayTitle: screenModel.dayTitle,
            dayItem: screenModel.dayItem,
            dayAddTitle: screenModel.dayAddTitle,
            weekListTitle: screenModel.weekListTitle,
            weekItems: screenModel.weekItems,
            onTapPlanWorkout: screenModel.didTapPlanWorkout,
            onTapSession: screenModel.didTapSession,
            onDeleteSession: screenModel.didDeleteSession,
        )
        .navigate(to: $screenModel.destination)
        .navigationTitle(screenModel.weekTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .scrollEdgeEffectHidden(true, for: .top)
        // A bar item, drawn like `AppToolbar`'s word buttons: plain text on
        // the system's glass.
        .toolbar {
            if screenModel.showsToday {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: screenModel.didTapToday) {
                        Text("Today")
                            .font(FTFonts.body)
                            .foregroundStyle(FTColors.textPrimary)
                            .padding(.horizontal, 8)
                            .frame(height: 35)
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .bottomSheet(item: $screenModel.planningDay, height: { _ in PlanDayMetrics.sheetHeight }) { day in
            PlanDayScreen(
                day: day,
                onOpenWorkout: screenModel.didOpenWorkoutWhilePlanning,
                onTapNewWorkout: screenModel.didTapNewWorkoutWhilePlanning,
            )
        }
    }
}
