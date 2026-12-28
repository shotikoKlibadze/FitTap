import Foundation

/// One of an exercise's recent sessions, ready for `SessionCard`: the day,
/// the top set's weight ("20 kg", "BW", "1 min") and how it's meant
/// ("/side", "/hand", or nothing), each set's reps (or a hold's time) and
/// whether it failed, and how it felt when that was rated.
struct ExerciseSessionItem: Identifiable, Hashable {
    /// One set: its reps ("8") or a hold's time ("45 s"), and whether it
    /// failed.
    struct SetResult: Hashable {
        let text: String
        let failed: Bool
    }

    let id: UUID
    let title: String
    let value: String
    /// "/side" or "/hand", written lighter after the value; nil when the
    /// weight is the whole load.
    let valueSuffix: String?
    /// In the order they were done.
    let sets: [SetResult]
    let effort: Effort?

    /// A set failed: the session reads as failed, whatever its rating.
    var failed: Bool { sets.contains(where: \.failed) }

    init(id: UUID, title: String, value: String, valueSuffix: String? = nil, sets: [SetResult], effort: Effort?) {
        self.id = id
        self.title = title
        self.value = value
        self.valueSuffix = valueSuffix
        self.sets = sets
        self.effort = effort
    }
}

#if DEBUG
extension ExerciseSessionItem {
    /// Sets of these reps; those at `failed` positions (from 0) failed.
    static func reps(_ reps: [Int], failed: Set<Int> = []) -> [SetResult] {
        reps.enumerated().map { SetResult(text: "\($1)", failed: failed.contains($0)) }
    }

    static let samples: [ExerciseSessionItem] = [
        ExerciseSessionItem(id: UUID(), title: "Thu, Dec 3", value: "21.25 kg", valueSuffix: "/side", sets: reps([8, 8, 8, 8]), effort: .hard),
        ExerciseSessionItem(id: UUID(), title: "Wed, Nov 18", value: "20 kg", valueSuffix: "/side", sets: reps([8, 8, 8, 8]), effort: .medium),
        ExerciseSessionItem(id: UUID(), title: "Wed, Nov 11", value: "20 kg", valueSuffix: "/side", sets: reps([8, 8, 8, 6], failed: [3]), effort: .hard),
        ExerciseSessionItem(id: UUID(), title: "Fri, Oct 30", value: "20 kg", valueSuffix: "/side", sets: reps([8, 8, 6, 5], failed: [2, 3]), effort: nil),
        ExerciseSessionItem(id: UUID(), title: "Wed, Oct 21", value: "17.5 kg", valueSuffix: "/side", sets: reps([8, 8, 8, 8]), effort: .easy),
        ExerciseSessionItem(id: UUID(), title: "Fri, Oct 9", value: "17.5 kg", valueSuffix: "/side", sets: reps([8, 8, 8]), effort: nil),
    ]
}
#endif
