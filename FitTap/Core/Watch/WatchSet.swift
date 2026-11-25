import Foundation

/// One set of an exercise as the Watch shows it while working out: just its
/// words, written on the phone. Shared by both targets.
nonisolated struct WatchSet: Codable, Sendable, Hashable, Identifiable {
    /// The set's id inside its exercise.
    let id: UUID
    /// Reps and weight, no unit: "10 × 20", "8 × BW"; a hold "60 s".
    let title: String

    #if DEBUG
    static func samples(_ titles: [String]) -> [WatchSet] {
        titles.map { WatchSet(id: UUID(), title: $0) }
    }
    #endif
}
