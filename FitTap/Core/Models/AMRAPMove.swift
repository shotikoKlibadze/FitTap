import Foundation

/// One move in an AMRAP's round: an exercise and how many reps of it make
/// up its share of a round — "5 pull-ups".
struct AMRAPMove: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var exerciseID: UUID
    var reps: Int
    /// The load, read the way the exercise's sets read it: the weight for a
    /// weighted exercise, the added weight for a bodyweight one (nil = just
    /// bodyweight).
    var weight: Double?

    init(id: UUID = UUID(), exerciseID: UUID, reps: Int, weight: Double? = nil) {
        self.id = id
        self.exerciseID = exerciseID
        self.reps = reps
        self.weight = weight
    }
}
