import Foundation

extension [WorkoutExercise] {
    /// Takes the moves picked in Add Exercise's AMRAP mode into the workout:
    /// a new AMRAP block at the end, or more moves on the block they were
    /// picked for. Each move arrives with 10 reps, and 10 kg for a weighted
    /// exercise (just bodyweight for a bodyweight one). Ids missing from
    /// `catalog`, and exercises that can't be a move, are skipped; a pick
    /// with nothing left adds no block.
    mutating func addAMRAP(_ pick: AMRAPPick, from catalog: [UUID: Exercise]) {
        let moves = pick.exerciseIDs.compactMap { id -> AMRAPMove? in
            guard let exercise = catalog[id], exercise.fitsAMRAP else { return nil }
            return AMRAPMove(exerciseID: id, reps: 10, weight: exercise.kind == .weightlifting ? 10 : nil)
        }
        guard !moves.isEmpty else { return }
        if let blockID = pick.blockID, let index = firstIndex(where: { $0.id == blockID && $0.amrap != nil }) {
            self[index].amrap?.moves.append(contentsOf: moves)
        } else {
            // One assignment, so an owner that saves on change saves once.
            self = self + [.amrapBlock(AMRAPEntry(moves: moves), order: count)]
        }
    }
}
