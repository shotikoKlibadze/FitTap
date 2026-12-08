import Foundation

/// One option card on the coach's brief, ready to draw: "A · Load jump ·
/// 27.5 kg × 6", what it means, why pick it, and its tags.
///
/// A card comes from one of two places. Swift's own options carry a
/// `kind`, which makes them selectable and adoptable. The cloud model's
/// choices have none: they are shown to be read, and can't be adopted
/// yet, because nothing has checked their numbers.
struct CoachOptionItem: Identifiable, Hashable {
    /// Which of Swift's options this is; nil for a choice the model wrote.
    let kind: ProgressionOptionKind?
    /// "A", "B", "C".
    let letter: String
    let accent: CoachOptionAccent
    /// "Load jump".
    let title: String
    /// "27.5 kg /side × 6".
    let target: String
    /// "Add weight, let reps drop"; nil leaves the line out.
    let subtitle: String?
    /// Why someone would pick it.
    let detail: String
    let tags: [CoachOptionTag]

    var id: String { letter }
}

#if DEBUG
extension CoachOptionItem {
    static let samples: [CoachOptionItem] = [
        CoachOptionItem(
            kind: .loadJump,
            letter: "A",
            accent: .strength,
            title: "Load jump",
            target: "27.5 kg /side × 6",
            subtitle: "Add weight, let reps drop",
            detail: "The biggest strength step. Reps build back to 8 over the next few weeks.",
            tags: [CoachOptionTag(title: "Recommended", style: .recommended), CoachOptionTag(title: "Best for strength", style: .strength)],
        ),
        CoachOptionItem(
            kind: .holdReps,
            letter: "B",
            accent: .risky,
            title: "Hold reps",
            target: "27.5 kg /side × 8",
            subtitle: "Add weight, keep your reps",
            detail: "The fastest progress when it works, and the most likely to end in missed sets. Only on a fresh day.",
            tags: [CoachOptionTag(title: "Aggressive", style: .risky)],
        ),
        CoachOptionItem(
            kind: .repClimb,
            letter: "C",
            accent: .muscle,
            title: "Rep climb",
            target: "25 kg /side × 9",
            subtitle: "Keep weight, add reps",
            detail: "Easiest on joints and recovery. Add weight once you reach 10 clean reps.",
            tags: [CoachOptionTag(title: "Best for muscle", style: .muscle)],
        ),
    ]

    /// Choices as the cloud model writes them: no kind, no subtitle.
    static let modelSamples: [CoachOptionItem] = [
        CoachOptionItem(
            kind: nil,
            letter: "A",
            accent: .muscle,
            title: "Repeat the weight",
            target: "21.25 kg × 4 sets of 8",
            subtitle: nil,
            detail: "It felt hard last time, and a second clean session will show the weight is yours.",
            tags: [CoachOptionTag(title: "Recommended", style: .recommended), CoachOptionTag(title: "Safest", style: .muscle)],
        ),
        CoachOptionItem(
            kind: nil,
            letter: "B",
            accent: .risky,
            title: "Step up",
            target: "22.5 kg × 4 sets of 8",
            subtitle: nil,
            detail: "Every set was finished, though expect the effort to rise and possibly some missed sets.",
            tags: [CoachOptionTag(title: "Aggressive", style: .risky)],
        ),
        CoachOptionItem(
            kind: nil,
            letter: "C",
            accent: .strength,
            title: "Drop back",
            target: "20 kg × 4 sets of 8",
            subtitle: nil,
            detail: "A weight that felt medium, to rebuild clean sets before coming back.",
            tags: [],
        ),
    ]
}
#endif
