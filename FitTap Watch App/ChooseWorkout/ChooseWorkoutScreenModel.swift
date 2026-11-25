import Foundation
import Observation

/// The user's workouts, to pick one for a day.
@MainActor
@Observable
final class ChooseWorkoutScreenModel {
    private let store: WatchStore
    var destination: ChooseWorkoutScreenDestination?

    init(store: WatchStore) {
        self.store = store
    }

    var workouts: [WatchTemplateItem] {
        store.week.templates.map { WatchTemplateItem(template: $0) }
    }

    func didTapWorkout(_ id: UUID) {
        guard let template = store.week.templates.first(where: { $0.id == id }) else { return }
        destination = .workoutDetail(template)
    }
}
