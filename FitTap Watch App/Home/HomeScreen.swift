import SwiftUI

/// The Watch app's first screen: this week, and the selected day's workout.
struct HomeScreen: View {
    private let store: WatchStore
    @State private var screenModel: HomeScreenModel

    init(store: WatchStore) {
        self.store = store
        _screenModel = State(initialValue: HomeScreenModel(store: store))
    }

    var body: some View {
        NavigationStack {
            HomeView(
                days: screenModel.days,
                dayTitle: screenModel.dayTitle,
                canAddWorkout: screenModel.canAddWorkout,
                workouts: screenModel.workouts,
                onSelectDay: screenModel.didSelectDay,
                onTapStart: screenModel.didTapStart,
                onTapAddWorkout: screenModel.didTapAddWorkout,
                onDeleteWorkout: screenModel.didDeleteWorkout,
            )
            .navigationDestination(item: $screenModel.destination) { destination in
                switch destination {
                case .chooseWorkout(let day):
                    ChooseWorkoutScreen(store: store, day: day, onAdded: screenModel.didFinishAdding)
                }
            }
        }
        // A workout in progress covers Home. The system puts its own ✕ at
        // the top left, which closes the session like Cancel does, without
        // asking; nothing is saved either way.
        .fullScreenCover(item: $screenModel.session) { workout in
            SessionScreen(store: store, workout: workout, onClose: screenModel.didCloseSession)
        }
    }
}
