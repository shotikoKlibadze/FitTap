import Foundation

extension WorkoutTemplate {
    /// Whether the workout has this exercise.
    func contains(exercise exerciseID: UUID) -> Bool {
        exercises.contains { $0.exerciseID == exerciseID }
    }

    /// The workout with every set of the exercise planned at this weight and
    /// these reps; how many sets there are stays the same. Nil when the
    /// exercise isn't in it.
    func planning(exercise exerciseID: UUID, weight: Double, reps: Int) -> WorkoutTemplate? {
        guard contains(exercise: exerciseID) else { return nil }
        var changed = self
        for index in changed.exercises.indices where changed.exercises[index].exerciseID == exerciseID {
            for setIndex in changed.exercises[index].sets.indices {
                changed.exercises[index].sets[setIndex].weight = weight
                changed.exercises[index].sets[setIndex].reps = reps
            }
        }
        return changed
    }
}
