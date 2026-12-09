import Foundation

/// One of an exercise's recent sessions, ready for `SessionCard`: the day,
/// the top set's weight ("20 kg", "BW", "1 min") and how it's meant
/// ("/side", "/hand", or nothing), its sets and reps ("4×8"), whether a set
/// failed, and how it felt when that was rated.
struct ExerciseSessionItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    let value: String
    /// "/side" or "/hand", written lighter after the value; nil when the
    /// weight is the whole load.
    let valueSuffix: String?
    let sets: String
    let failed: Bool
    let effort: Effort?

    init(id: UUID, title: String, value: String, valueSuffix: String? = nil, sets: String, failed: Bool, effort: Effort?) {
        self.id = id
        self.title = title
        self.value = value
        self.valueSuffix = valueSuffix
        self.sets = sets
        self.failed = failed
        self.effort = effort
    }
}

#if DEBUG
extension ExerciseSessionItem {
    static let samples: [ExerciseSessionItem] = [
        ExerciseSessionItem(id: UUID(), title: "Fri, Oct 30", value: "20 kg", valueSuffix: "/side", sets: "4×8", failed: false, effort: .easy),
        ExerciseSessionItem(id: UUID(), title: "Wed, Oct 21", value: "17.5 kg", valueSuffix: "/side", sets: "4×8", failed: false, effort: .medium),
        ExerciseSessionItem(id: UUID(), title: "Wed, Oct 14", value: "17.5 kg", valueSuffix: "/side", sets: "4×8", failed: true, effort: nil),
        ExerciseSessionItem(id: UUID(), title: "Fri, Sep 18", value: "27.5 kg", valueSuffix: "/side", sets: "4×6", failed: false, effort: .hard),
        ExerciseSessionItem(id: UUID(), title: "Fri, Sep 4", value: "27.5 kg", valueSuffix: "/side", sets: "4×6", failed: false, effort: nil),
        ExerciseSessionItem(id: UUID(), title: "Fri, Aug 14", value: "27.5 kg", valueSuffix: "/side", sets: "4×6", failed: false, effort: .medium),
        ExerciseSessionItem(id: UUID(), title: "Fri, Aug 7", value: "25 kg", valueSuffix: "/side", sets: "4×6", failed: false, effort: .easy),
        ExerciseSessionItem(id: UUID(), title: "Wed, Jul 29", value: "22.5 kg", valueSuffix: "/side", sets: "4×6", failed: true, effort: nil),
    ]
}
#endif
