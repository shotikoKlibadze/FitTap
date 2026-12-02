import Foundation

/// One option card on the coach's brief, ready to draw: "A · Load jump ·
/// 27.5 kg × 6", what it means, why pick it, and its tags.
struct CoachOptionItem: Identifiable, Hashable {
    let id: ProgressionOptionKind
    /// "A", "B", "C".
    let letter: String
    /// "Load jump".
    let title: String
    /// "27.5 kg /side × 6".
    let target: String
    /// "Add weight, let reps drop".
    let subtitle: String
    /// Why someone would pick it.
    let detail: String
    let tags: [CoachOptionTag]
}

#if DEBUG
extension CoachOptionItem {
    static let samples: [CoachOptionItem] = [
        CoachOptionItem(
            id: .loadJump,
            letter: "A",
            title: "Load jump",
            target: "27.5 kg /side × 6",
            subtitle: "Add weight, let reps drop",
            detail: "The biggest strength step. Reps build back to 8 over the next few weeks.",
            tags: [CoachOptionTag(title: "Recommended", style: .recommended), CoachOptionTag(title: "Best for strength", style: .strength)],
        ),
        CoachOptionItem(
            id: .holdReps,
            letter: "B",
            title: "Hold reps",
            target: "27.5 kg /side × 8",
            subtitle: "Add weight, keep your reps",
            detail: "The fastest progress when it works, and the most likely to end in missed sets. Only on a fresh day.",
            tags: [CoachOptionTag(title: "Aggressive", style: .risky)],
        ),
        CoachOptionItem(
            id: .repClimb,
            letter: "C",
            title: "Rep climb",
            target: "25 kg /side × 9",
            subtitle: "Keep weight, add reps",
            detail: "Easiest on joints and recovery. Add weight once you reach 10 clean reps.",
            tags: [CoachOptionTag(title: "Best for muscle", style: .muscle)],
        ),
    ]
}
#endif
