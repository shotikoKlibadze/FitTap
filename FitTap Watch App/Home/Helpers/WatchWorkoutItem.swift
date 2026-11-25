import SwiftUI

/// A `WatchWorkout` reduced to what `WatchWorkoutCard` draws, with its status
/// worked out from the Watch's own clock.
struct WatchWorkoutItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let dotColor: Color
    let summary: String
    let status: WatchDayStatus

    /// Anything not yet done can be started.
    var canStart: Bool {
        status != .done
    }

    /// Only a workout still ahead can be taken off its day.
    var canDelete: Bool {
        status == .planned
    }

    init(workout: WatchWorkout, status: WatchDayStatus) {
        id = workout.id
        title = workout.name
        dotColor = Color(workout.color)
        summary = workout.summary
        self.status = status
    }
}

#if DEBUG
extension WatchWorkoutItem {
    static let samples: [WatchWorkoutItem] = [
        WatchWorkoutItem(workout: .sample, status: .planned),
    ]
}

extension WatchWorkout {
    static let sample = WatchWorkout(
        id: UUID(),
        name: "Push Day",
        color: Color.pink.resolve(in: EnvironmentValues()),
        day: .now,
        isDone: false,
        summary: "3 exercises · 7 sets",
        exercises: WatchExercise.samples,
    )
}
#endif
