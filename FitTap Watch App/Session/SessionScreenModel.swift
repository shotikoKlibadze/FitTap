import Foundation
import Observation
import SwiftUI

/// A workout being done on the Watch: which sets are checked, how each
/// exercise felt, and since when. Everything stays here, in memory, until
/// Finish hands it to the store; Cancel simply drops it, and the workout is
/// still planned.
@MainActor
@Observable
final class SessionScreenModel {
    private let store: WatchStore
    private let workout: WatchWorkout
    let startedAt = Date.now
    private(set) var exercises: [SessionExerciseItem]

    init(store: WatchStore, workout: WatchWorkout) {
        self.store = store
        self.workout = workout
        exercises = workout.exercises.map { SessionExerciseItem(exercise: $0) }
    }

    /// The colour the user gave the workout; it tints the whole session.
    var color: Color {
        Color(workout.color)
    }

    /// "6 of 7 sets checked" — done and failed both count as checked.
    var checkedText: String {
        let sets = exercises.flatMap(\.sets)
        return "\(sets.count { $0.status != .open }) of \(sets.count) sets checked"
    }

    /// Writes the check's pick onto the set. The effort goes when the
    /// exercise stops asking for it: a set failed or unchecked.
    func didChangeSet(exerciseID: UUID, setID: UUID, to status: WatchCompletionButton.Status) {
        guard
            let exercise = exercises.firstIndex(where: { $0.id == exerciseID }),
            let set = exercises[exercise].sets.firstIndex(where: { $0.id == setID })
        else { return }
        exercises[exercise].sets[set].status = status
        if !exercises[exercise].asksEffort {
            exercises[exercise].effort = nil
        }
    }

    func didPickEffort(exerciseID: UUID, effort: WatchEffort?) {
        guard let exercise = exercises.firstIndex(where: { $0.id == exerciseID }) else { return }
        exercises[exercise].effort = effort
    }

    /// Hands the workout to the store as done; the Screen then closes.
    func didTapFinish() {
        store.finish(WatchSessionResult(
            sessionID: workout.id,
            startedAt: startedAt,
            endedAt: .now,
            exercises: exercises.map { exercise in
                WatchSessionResult.Exercise(
                    sets: exercise.sets.map { set in
                        switch set.status {
                        case .open: .open
                        case .done: .done
                        case .failed: .failed
                        }
                    },
                    effort: exercise.effort?.rawValue,
                )
            },
        ))
    }
}
