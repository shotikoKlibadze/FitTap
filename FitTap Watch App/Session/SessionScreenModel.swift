import Foundation
import Observation
import SwiftUI

/// A workout being done on the Watch, as its screen shows it. The workout
/// itself lives in `WatchWorkoutManager`, which records it and keeps it in
/// step with the iPhone; this model reads it and forwards every check and
/// rating there.
@MainActor
@Observable
final class SessionScreenModel {
    private let workoutManager: WatchWorkoutManager
    /// The workout as it was when the screen opened, shown while the screen
    /// closes after the manager has let it go.
    private let opened: LiveWorkoutSnapshot?

    init(workoutManager: WatchWorkoutManager) {
        self.workoutManager = workoutManager
        opened = workoutManager.workout
    }

    private var workout: LiveWorkoutSnapshot? {
        workoutManager.workout ?? opened
    }

    var startedAt: Date {
        workout?.startedAt ?? .now
    }

    /// The colour the user gave the workout; it tints the whole session.
    var color: Color {
        workout.map { Color($0.color) } ?? WatchColors.greenAccent
    }

    var exercises: [SessionExerciseItem] {
        guard let workout else { return [] }
        return workout.exercises.map { SessionExerciseItem(exercise: $0, in: workout) }
    }

    /// "6 of 7 sets checked" — done and failed both count as checked.
    var checkedText: String {
        let sets = exercises.flatMap(\.sets)
        return "\(sets.count { $0.status != .open }) of \(sets.count) sets checked"
    }

    /// The manager also drops the exercise's rating once it's no longer
    /// asked for: a set failed or unchecked.
    func didChangeSet(exerciseID: UUID, setID: UUID, to status: WatchCompletionButton.Status) {
        let state: WatchSessionResult.SetState = switch status {
        case .open: .open
        case .done: .done
        case .failed: .failed
        }
        workoutManager.setState(of: setID, to: state)
    }

    func didPickEffort(exerciseID: UUID, effort: WatchEffort?) {
        workoutManager.setEffort(of: exerciseID, to: effort?.rawValue)
    }

    func didTapFinish() {
        workoutManager.finish()
    }

    func didTapCancel() {
        workoutManager.cancel()
    }
}
