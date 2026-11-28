import Foundation

/// One exercise while working out: one page of the session.
struct SessionExerciseItem: Identifiable, Hashable {
    let id: UUID
    let name: String
    /// What's planned in one line, shown when there are no sets to check
    /// (cardio): "30 min · 6 km".
    let detail: String
    var sets: [SessionSetItem]
    var effort: WatchEffort?

    /// "How did it feel?" is asked only once every set is done. A failed
    /// set already says it was hard, so it never asks then — as on the
    /// iPhone.
    var asksEffort: Bool {
        !sets.isEmpty && sets.allSatisfy { $0.status == .done }
    }

    /// Every set has been checked, done or failed.
    var isChecked: Bool {
        !sets.isEmpty && sets.allSatisfy { $0.status != .open }
    }

    /// Nothing left to do here: every set is checked, and the effort is
    /// picked if it was asked for. The session then moves on by itself.
    var isComplete: Bool {
        isChecked && (!asksEffort || effort != nil)
    }

    /// One exercise of a live workout, with what's checked and rated in it
    /// so far; without one, nothing is.
    init(exercise: WatchExercise, in workout: LiveWorkoutSnapshot? = nil) {
        id = exercise.id
        name = exercise.name
        detail = exercise.detail
        sets = exercise.sets.enumerated().map { index, set in
            let status: WatchCompletionButton.Status = switch workout?.state(ofSet: set.id) ?? .open {
            case .open: .open
            case .done: .done
            case .failed: .failed
            }
            return SessionSetItem(id: set.id, number: index + 1, title: set.title, status: status)
        }
        effort = workout?.efforts[exercise.id].flatMap(WatchEffort.init(rawValue:))
    }
}

#if DEBUG
extension SessionExerciseItem {
    static let samples = WatchExercise.samples.map { SessionExerciseItem(exercise: $0) }
}
#endif
