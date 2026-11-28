import SwiftUI

/// The Watch app's first screen: this week, and the selected day's workout.
struct HomeScreen: View {
    private let store: WatchStore
    private let workoutManager: WatchWorkoutManager
    @State private var screenModel: HomeScreenModel

    init(store: WatchStore, workoutManager: WatchWorkoutManager) {
        self.store = store
        self.workoutManager = workoutManager
        _screenModel = State(initialValue: HomeScreenModel(store: store, workoutManager: workoutManager))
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
        // A workout in progress covers Home, whichever device started it.
        // The system puts its own ✕ at the top left, which cancels the
        // workout like Cancel does, without asking; nothing is saved.
        .fullScreenCover(isPresented: $screenModel.isWorkingOut) {
            SessionScreen(workoutManager: workoutManager)
        }
    }
}
