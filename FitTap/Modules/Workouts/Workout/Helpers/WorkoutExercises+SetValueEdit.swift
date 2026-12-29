import Foundation

extension [WorkoutExercise] {
    /// Writes a value picked in the set value picker into the set (or cardio
    /// entry) it was picked for. Reps, weight and hold time carry down to
    /// every set after it too — change set 2 and sets 3, 4… follow; the sets
    /// above stay. In an AMRAP block the value goes to the one move it was
    /// picked for, or to the block's time. Unknown ids change nothing.
    mutating func apply(_ edit: SetValueEdit) {
        guard let exerciseIndex = firstIndex(where: { $0.id == edit.workoutExerciseID }) else { return }
        guard self[exerciseIndex].amrap == nil else {
            self[exerciseIndex].amrap?.apply(edit)
            return
        }
        switch edit.field {
        case .reps, .weight, .holdTime:
            let sets = self[exerciseIndex].sets
            guard let setIndex = sets.firstIndex(where: { $0.id == edit.setID }) else { return }
            for index in setIndex..<sets.endIndex {
                switch edit.field {
                case .reps: self[exerciseIndex].sets[index].reps = Int(edit.value)
                case .holdTime: self[exerciseIndex].sets[index].duration = edit.value
                default: self[exerciseIndex].sets[index].weight = edit.value
                }
            }
        case .duration:
            self[exerciseIndex].cardio?.duration = edit.value * 60
        case .distance:
            self[exerciseIndex].cardio?.distanceMeters = edit.value * 1000
        }
    }
}

private extension AMRAPEntry {
    /// Minutes for the block; reps or weight for the move the edit names
    /// (its id travels as the edit's `setID`). A weight of zero clears it:
    /// back to plain bodyweight.
    mutating func apply(_ edit: SetValueEdit) {
        if edit.field == .duration {
            minutes = Int(edit.value)
            return
        }
        guard let index = moves.firstIndex(where: { $0.id == edit.setID }) else { return }
        switch edit.field {
        case .reps: moves[index].reps = Int(edit.value)
        case .weight: moves[index].weight = edit.value > 0 ? edit.value : nil
        case .duration, .distance, .holdTime: break
        }
    }
}
