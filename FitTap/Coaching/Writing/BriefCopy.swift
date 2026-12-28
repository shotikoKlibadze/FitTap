import FoundationModels

/// The shape the cloud model fills for a coach's brief: an analysis, then
/// one choice for each of three named slots.
///
/// The model writes into this type directly, so nothing has to be parsed
/// out of free text, and the screen can draw each choice as a card. The
/// fields are declared in reading order because the model fills them in
/// that order: the analysis streams first, then the three choices.
///
/// The choices are three named fields and not a list on purpose. A list
/// lets the model write two, or four, in any order. Named fields can't be
/// skipped, added to or reordered, so card A is always the recommended
/// choice, B the harder one and C the alternative (`BriefSlot`). Whether
/// the model put the right kind of choice in each is a separate question,
/// answered by `BriefSlotCheck`.
@Generable
struct BriefCopy {
    @Guide(description: "One paragraph of 6 sentences: how it has gone, then how to move forward and why")
    var analysis: String

    @Guide(description: "What you would do for the next sessions")
    var recommended: Choice

    @Guide(description: "A harder option than the recommended one")
    var harder: Choice

    @Guide(description: "A different, gentler or sideways option that fits how the exercise is going")
    var alternative: Choice

    /// One choice. See `BriefChoice` for what each field means on screen.
    @Generable
    struct Choice {
        @Guide(description: "Two to four words naming the move, such as \"Repeat the weight\" or \"Step up\"")
        var title: String

        @Guide(description: "Exactly what to do, as short as possible, such as \"21.25 kg × 4 sets of 8\"")
        var target: String

        @Guide(description: "The weight for every set, in kg, as a number only; 0 when the choice uses no weight")
        var weight: Double

        @Guide(description: "The reps per set, as a whole number; 0 when the choice is measured in time")
        var reps: Int

        @Guide(description: "One sentence saying why")
        var reason: String

        @Guide(description: "Zero, one or two tags that truly fit this choice")
        var tags: [BriefTag]
    }
}
