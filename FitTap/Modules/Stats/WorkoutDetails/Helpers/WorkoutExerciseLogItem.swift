import Foundation

/// One exercise of a finished workout, ready for `WorkoutExerciseList`:
/// its name, whether it set a new best, how it felt, and its sets as chips.
struct WorkoutExerciseLogItem: Identifiable, Hashable {
    let id: UUID
    let name: String
    let isNewBest: Bool
    /// How it felt; nil when it wasn't rated.
    let effort: Effort?
    /// No set of it was checked off.
    let isNotDone: Bool
    let chips: [WorkoutSetChip]
}

#if DEBUG
extension WorkoutExerciseLogItem {
    static let samples: [WorkoutExerciseLogItem] = [
        WorkoutExerciseLogItem(id: UUID(), name: "Bench Press", isNewBest: true, effort: .hard, isNotDone: false, chips: chips(["10×20", "10×20", "6×22.5", "6×22.5"])),
        WorkoutExerciseLogItem(id: UUID(), name: "Incline Press", isNewBest: false, effort: .hard, isNotDone: false, chips: chips(["8×17.5", "8×17.5", "8×17.5"]) + [WorkoutSetChip(id: UUID(), text: "5×17.5", style: .failed)]),
        WorkoutExerciseLogItem(id: UUID(), name: "Shoulder Press", isNewBest: false, effort: .medium, isNotDone: false, chips: chips(["10×12.5", "10×12.5", "10×12.5"])),
        WorkoutExerciseLogItem(id: UUID(), name: "Cable Fly", isNewBest: false, effort: .easy, isNotDone: false, chips: chips(["12×25", "12×25", "12×25"])),
        WorkoutExerciseLogItem(id: UUID(), name: "Lateral Raise", isNewBest: false, effort: nil, isNotDone: true, chips: ["12×8", "12×8"].map { WorkoutSetChip(id: UUID(), text: $0, style: .notDone) }),
    ]

    private static func chips(_ texts: [String]) -> [WorkoutSetChip] {
        texts.map { WorkoutSetChip(id: UUID(), text: $0, style: .done) }
    }
}
#endif
