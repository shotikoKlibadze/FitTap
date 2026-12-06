import DesignSystem
import NavigatorUI
import SwiftUI

/// The Workouts tab: every workout the user made, plus "New workout".
/// Its title is the navigation bar's large title, as on every tab root,
/// which shrinks into the bar as the grid scrolls.
///
/// The shrunk bar wears the app toolbar's look, not the system's: no
/// frosted material, no hairline, no scroll blur. The view's
/// `largeTitleFade()` fades the screen background in behind it once the
/// title has shrunk.
struct WorkoutsScreen: View {
    @State private var screenModel = WorkoutsScreenModel()

    var body: some View {
        WorkoutsView(
            workouts: screenModel.workouts,
            onTapNewWorkout: screenModel.didTapNewWorkout,
            onTapWorkout: screenModel.didTapWorkout,
        )
        .navigate(to: $screenModel.destination)
        .navigationTitle("Workouts")
        .navigationBarTitleDisplayMode(.large)
        .toolbarBackgroundVisibility(.hidden, for: .navigationBar)
        .scrollEdgeEffectHidden(true, for: .top)
    }
}
