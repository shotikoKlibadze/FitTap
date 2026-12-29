import Foundation

/// One exercise inside a workout (template or logged session), referencing the
/// canonical `Exercise` by id. Strength/bodyweight exercises fill `sets`;
/// cardio fills `cardio` and leaves `sets` empty. An AMRAP block fills
/// `amrap`, has no sets, and carries `AMRAPEntry.blockExerciseID`.
struct WorkoutExercise: Identifiable, Hashable, Codable, Sendable {
    let id: UUID
    var exerciseID: UUID
    /// Position within the workout.
    var order: Int
    var sets: [SetEntry]
    var cardio: CardioEntry?
    /// Set when this entry is an AMRAP block and not a single exercise.
    var amrap: AMRAPEntry?
    /// How it felt, rated after its last set is done; `nil` until rated (or
    /// if the user skips it). Only meaningful in a logged session.
    var effort: Effort?

    init(
        id: UUID = UUID(),
        exerciseID: UUID,
        order: Int,
        sets: [SetEntry] = [],
        cardio: CardioEntry? = nil,
        amrap: AMRAPEntry? = nil,
        effort: Effort? = nil,
    ) {
        self.id = id
        self.exerciseID = exerciseID
        self.order = order
        self.sets = sets
        self.cardio = cardio
        self.amrap = amrap
        self.effort = effort
    }

    /// A new AMRAP block at `order`.
    static func amrapBlock(_ amrap: AMRAPEntry, order: Int) -> WorkoutExercise {
        WorkoutExercise(exerciseID: AMRAPEntry.blockExerciseID, order: order, amrap: amrap)
    }

    /// Every set is checked off, so the exercise is finished and can be
    /// rated. An exercise without sets (cardio) never counts as done here.
    var allSetsLogged: Bool {
        !sets.isEmpty && sets.allSatisfy { $0.loggedAt != nil }
    }

    /// Every set checked off and none failed. Only then is "How did it
    /// feel?" asked: a failed set already says it was hard.
    var allSetsCompleted: Bool {
        allSetsLogged && !sets.contains(where: \.failed)
    }
}
