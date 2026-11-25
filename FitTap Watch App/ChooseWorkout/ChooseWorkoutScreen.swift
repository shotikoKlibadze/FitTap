import SwiftUI

/// Pushed from a day with nothing planned: the user's workouts. Tapping one
/// opens its details, where it can be added to that day.
struct ChooseWorkoutScreen: View {
    private let store: WatchStore
    private let day: Date
    private let onAdded: () -> Void
    @State private var screenModel: ChooseWorkoutScreenModel

    /// - Parameter onAdded: Called once a workout was added to `day`; the
    ///   owner then goes back to Home.
    init(store: WatchStore, day: Date, onAdded: @escaping () -> Void) {
        self.store = store
        self.day = day
        self.onAdded = onAdded
        _screenModel = State(initialValue: ChooseWorkoutScreenModel(store: store))
    }

    var body: some View {
        ChooseWorkoutView(
            workouts: screenModel.workouts,
            onTapWorkout: screenModel.didTapWorkout,
        )
        .navigationTitle("Choose Workout")
        .navigationDestination(item: $screenModel.destination) { destination in
            switch destination {
            case .workoutDetail(let template):
                WorkoutDetailScreen(store: store, template: template, day: day, onAdded: onAdded)
            }
        }
    }
}
