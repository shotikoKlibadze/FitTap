import Foundation

/// One exercise of a workout as the Watch shows it: already formatted on
/// the phone, so the Watch needs neither the exercise catalog nor the rules
/// for writing a weight. Shared by both targets.
nonisolated struct WatchExercise: Codable, Sendable, Hashable, Identifiable {
    /// The exercise's id inside its workout.
    let id: UUID
    let name: String
    /// What's planned, in one line: "3 × 10 · 20 kg", "2 × 8 · BW"; cardio
    /// "30 min · 6 km".
    let detail: String
    /// Its sets in order, to check off while working out. Cardio has none.
    let sets: [WatchSet]

    #if DEBUG
    static let samples: [WatchExercise] = [
        WatchExercise(id: UUID(), name: "Bench Press", detail: "3 × 10 · 20 kg", sets: WatchSet.samples(["10 × 20", "10 × 20", "8 × 17.5"])),
        WatchExercise(id: UUID(), name: "Cable Fly", detail: "2 × 12 · 25 kg", sets: WatchSet.samples(["12 × 25", "12 × 25"])),
        WatchExercise(id: UUID(), name: "Pull-Up", detail: "2 × 8 · BW", sets: WatchSet.samples(["8 × BW", "8 × BW"])),
    ]
    #endif
}

nonisolated extension WatchExercise {
    /// An exercise sent before sets were included has none; it reads as an
    /// empty list rather than failing the whole week.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        detail = try container.decode(String.self, forKey: .detail)
        sets = try container.decodeIfPresent([WatchSet].self, forKey: .sets) ?? []
    }
}
