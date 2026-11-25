import Foundation

/// Where the Home screen can go.
enum HomeScreenDestination: Hashable, Identifiable {
    /// The user's workouts, to add one to `day`.
    case chooseWorkout(day: Date)

    var id: Self { self }
}
