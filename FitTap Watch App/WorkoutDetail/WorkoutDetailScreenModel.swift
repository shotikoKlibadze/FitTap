import Foundation
import Observation

/// One of the user's workouts, looked at before adding it to a day.
@MainActor
@Observable
final class WorkoutDetailScreenModel {
    private let store: WatchStore
    private let template: WatchWorkoutTemplate
    private let day: Date

    init(store: WatchStore, template: WatchWorkoutTemplate, day: Date) {
        self.store = store
        self.template = template
        self.day = day
    }

    var title: String {
        template.name
    }

    var summary: String {
        template.summary
    }

    var exercises: [WatchExercise] {
        template.exercises
    }

    /// Puts the workout on the day; the Screen then goes back to Home.
    func didTapAdd() {
        store.plan(template, on: day)
    }
}
