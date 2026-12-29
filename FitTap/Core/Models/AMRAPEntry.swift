import Foundation

/// An AMRAP block in a workout ("as many rounds as possible"): for
/// `minutes`, repeat the `moves` in order and count the rounds.
///
/// It sits in the workout's exercise list as a `WorkoutExercise` with this
/// entry set and no sets of its own, the way a cardio exercise carries a
/// `CardioEntry`.
struct AMRAPEntry: Hashable, Codable, Sendable {
    /// The time the block runs for.
    var minutes: Int
    /// One round, in the order it's done.
    var moves: [AMRAPMove]
    /// Rounds completed; nil until the block is logged.
    var rounds: Int?
    /// The count in progress while the block is being done; nil before it
    /// starts and once `rounds` is confirmed.
    var run: AMRAPRun?

    init(minutes: Int = AMRAPEntry.defaultMinutes, moves: [AMRAPMove] = [], rounds: Int? = nil, run: AMRAPRun? = nil) {
        self.minutes = minutes
        self.moves = moves
        self.rounds = rounds
        self.run = run
    }
}

extension AMRAPEntry {
    static let defaultMinutes = 20

    /// The `exerciseID` of every AMRAP block. A block is no single exercise,
    /// so this id is deliberately missing from the catalog: anything that
    /// looks an exercise up by id (stats, the coach, history) skips the
    /// block instead of mistaking it for an exercise with no sets.
    static let blockExerciseID = UUID(uuidString: "A3B1C0DE-7F2A-4E55-9C1B-AB5E11D0F00D") ?? UUID()
}
