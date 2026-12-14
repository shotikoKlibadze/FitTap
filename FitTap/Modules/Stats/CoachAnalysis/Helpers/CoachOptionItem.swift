import Foundation

/// One option card on the coach's brief, ready to draw: "A · Load jump ·
/// 27.5 kg × 6", what it means, why pick it, and its tags.
///
/// A card comes from one of three places: Swift's own options, the
/// choices the cloud model wrote, or the user's own numbers (the Custom
/// card, the only one with `fields`). All are picked the same way.
/// `weight` and `reps` are what adopting the card would plan; a card
/// without them can be read and picked but not adopted.
struct CoachOptionItem: Identifiable, Hashable {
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
    /// As entered for the exercise (per side, per hand…), in kg.
    let weight: Double?
    let reps: Int?
    /// Buttons for values the user sets by hand; empty on every card but
    /// Custom.
    var fields: [CoachOptionField] = []

    var id: String { letter }

    /// This card part-way through building itself on screen: its text cut
    /// to the first `letters` letters, and its tags held back until
    /// `showsTags`. The name, target and numbers are always there.
    func filled(letters: Int, showsTags: Bool) -> CoachOptionItem {
        CoachOptionItem(
            letter: letter,
            accent: accent,
            title: title,
            target: target,
            subtitle: subtitle,
            detail: String(detail.prefix(letters)),
            tags: showsTags ? tags : [],
            weight: weight,
            reps: reps,
            fields: fields,
        )
    }
}

#if DEBUG
extension CoachOptionItem {
    static let samples: [CoachOptionItem] = [
        CoachOptionItem(
            letter: "A",
            accent: .strength,
            title: "Load jump",
            target: "27.5 kg /side × 6",
            subtitle: "Add weight, let reps drop",
            detail: "The biggest strength step. Reps build back to 8 over the next few weeks.",
            tags: [CoachOptionTag(title: "Recommended", style: .recommended), CoachOptionTag(title: "Best for strength", style: .strength)],
            weight: 27.5,
            reps: 6,
        ),
        CoachOptionItem(
            letter: "B",
            accent: .risky,
            title: "Hold reps",
            target: "27.5 kg /side × 8",
            subtitle: "Add weight, keep your reps",
            detail: "The fastest progress when it works, and the most likely to end in missed sets. Only on a fresh day.",
            tags: [CoachOptionTag(title: "Aggressive", style: .risky)],
            weight: 27.5,
            reps: 8,
        ),
        CoachOptionItem(
            letter: "C",
            accent: .muscle,
            title: "Rep climb",
            target: "25 kg /side × 9",
            subtitle: "Keep weight, add reps",
            detail: "Easiest on joints and recovery. Add weight once you reach 10 clean reps.",
            tags: [CoachOptionTag(title: "Best for muscle", style: .muscle)],
            weight: 25,
            reps: 9,
        ),
    ]

    /// The card for the user's own numbers.
    static let customSample = CoachOptionItem(
        letter: "D",
        accent: .custom,
        title: "Custom",
        target: "21.25 kg /side × 8",
        subtitle: nil,
        detail: "Add your own:",
        tags: [],
        weight: 21.25,
        reps: 8,
        fields: [
            CoachOptionField(kind: .reps, title: "8 reps"),
            CoachOptionField(kind: .weight, title: "21.25 kg /side"),
        ],
    )

    /// Choices as the cloud model writes them: no subtitle.
    static let modelSamples: [CoachOptionItem] = [
        CoachOptionItem(
            letter: "A",
            accent: .strength,
            title: "Repeat the weight",
            target: "21.25 kg × 4 sets of 8",
            subtitle: nil,
            detail: "It felt hard last time, and a second clean session will show the weight is yours.",
            tags: [CoachOptionTag(title: "Recommended", style: .recommended), CoachOptionTag(title: "Safest", style: .muscle)],
            weight: 21.25,
            reps: 8,
        ),
        CoachOptionItem(
            letter: "B",
            accent: .risky,
            title: "Step up",
            target: "22.5 kg × 4 sets of 8",
            subtitle: nil,
            detail: "Every set was finished, though expect the effort to rise and possibly some missed sets.",
            tags: [CoachOptionTag(title: "Aggressive", style: .risky)],
            weight: 22.5,
            reps: 8,
        ),
        CoachOptionItem(
            letter: "C",
            accent: .muscle,
            title: "Drop back",
            target: "20 kg × 4 sets of 8",
            subtitle: nil,
            detail: "A weight that felt medium, to rebuild clean sets before coming back.",
            tags: [],
            weight: 20,
            reps: 8,
        ),
    ]
}
#endif
