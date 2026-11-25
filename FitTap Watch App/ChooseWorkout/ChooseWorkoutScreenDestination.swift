import Foundation

/// Where the workout picker can go.
enum ChooseWorkoutScreenDestination: Hashable, Identifiable {
    /// One workout's details, with the button that adds it.
    case workoutDetail(WatchWorkoutTemplate)

    var id: Self { self }
}
