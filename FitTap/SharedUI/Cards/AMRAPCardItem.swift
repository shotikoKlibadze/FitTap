import Foundation

/// An AMRAP block ready for `AMRAPCard`: its time and each move with its
/// reps and load already worded.
struct AMRAPCardItem: Hashable {
    /// One move of the round.
    struct Move: Identifiable, Hashable {
        let id: UUID
        let name: String
        /// "5"
        let reps: String
        /// "BW", "BW + 10", "20" — or "—" with no weight set.
        let weight: String
        /// "kg" after a plain weight; nil for a bodyweight move.
        let weightUnit: String?
    }

    /// "20 min"
    let time: String
    /// In the order of a round.
    let moves: [Move]

    /// The round on one line: "5 Pull-Up · 10 Push-Up · 15 Squats".
    var roundLine: String {
        moves.map { "\($0.reps) \($0.name)" }.joined(separator: " · ")
    }
}

extension AMRAPCardItem.Move {
    /// The load worth showing beside a move while working out: "16 kg",
    /// "BW + 10"; nil for plain bodyweight or no weight set.
    var loadText: String? {
        guard weight != "BW", weight != "—" else { return nil }
        return weightUnit.map { "\(weight) \($0)" } ?? weight
    }
}

extension AMRAPCardItem {
    /// Words an AMRAP for its card. A move whose exercise is gone from the
    /// catalog still shows, as "Exercise", so the round keeps its shape.
    init(_ amrap: AMRAPEntry, catalog: [UUID: Exercise], unit: WeightUnit = .kg) {
        time = "\(amrap.minutes) min"
        moves = amrap.moves.map { move in
            let exercise = catalog[move.exerciseID]
            let added = move.weight.flatMap { $0 > 0 ? LoadDisplayFormatter.trimmed($0) : nil }
            let isBodyweight = exercise?.kind == .bodyweight
            return Move(
                id: move.id,
                name: exercise?.name ?? "Exercise",
                reps: "\(move.reps)",
                weight: isBodyweight ? (added.map { "BW + \($0)" } ?? "BW") : (added ?? "—"),
                weightUnit: isBodyweight ? nil : unit.rawValue,
            )
        }
    }
}

#if DEBUG
extension AMRAPCardItem {
    static let sample = AMRAPCardItem(
        time: "20 min",
        moves: [
            Move(id: UUID(), name: "Pull-Up", reps: "5", weight: "BW", weightUnit: nil),
            Move(id: UUID(), name: "Push-Up", reps: "10", weight: "BW", weightUnit: nil),
            Move(id: UUID(), name: "Kettlebell Swing", reps: "15", weight: "16", weightUnit: "kg"),
        ],
    )
}
#endif
