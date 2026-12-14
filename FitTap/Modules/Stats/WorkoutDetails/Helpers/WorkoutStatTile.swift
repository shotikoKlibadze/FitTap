import Foundation

/// One number at the top of a finished workout: "Duration 52 min", "Sets
/// 21 in 6 exercises", "Volume 3,940 kg", "New best 1 Bench Press". The
/// tint washes the tile's corner: the workout's colour for its duration,
/// gold for a new best.
struct WorkoutStatTile: Identifiable, Hashable {
    enum Tint: Hashable {
        case none
        /// The workout's own colour.
        case workout
        /// Gold, and the number in gold too.
        case best
    }

    let id: String
    let title: String
    let value: String
    /// What the number counts, beside it: "min", "in 6 exercises".
    let unit: String
    var tint: Tint = .none
}

#if DEBUG
extension WorkoutStatTile {
    static let samples: [WorkoutStatTile] = [
        WorkoutStatTile(id: "duration", title: "Duration", value: "52", unit: "min", tint: .workout),
        WorkoutStatTile(id: "sets", title: "Sets", value: "21", unit: "in 6 exercises"),
        WorkoutStatTile(id: "volume", title: "Volume", value: "3,940", unit: "kg"),
        WorkoutStatTile(id: "bests", title: "New best", value: "1", unit: "Bench Press", tint: .best),
    ]
}
#endif
