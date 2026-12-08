import FoundationModels

/// The shape the cloud model fills for a coach's brief: an analysis, then
/// three choices.
///
/// The model writes into this type directly, so nothing has to be parsed
/// out of free text, and the screen can draw each choice as a card. The
/// fields are declared in reading order because the model fills them in
/// that order: the analysis streams first, then the choices one by one.
///
/// > Important: "Three choices" is asked for in words and not with a count
/// > guide. The Claude package strips count limits before sending the
/// > shape and the framework then checks them after decoding, so a count
/// > guide here could turn a fourth choice into a thrown error. The caller
/// > keeps the first three.
@Generable
struct BriefCopy {
    @Guide(description: "One short paragraph of 3 sentences analysing the progression")
    var analysis: String

    @Guide(description: "Exactly 3 choices for the next sessions, the recommended one first")
    var choices: [Choice]

    /// One choice. See `BriefChoice` for what each field means on screen.
    @Generable
    struct Choice {
        @Guide(description: "Two to four words naming the move, such as \"Repeat the weight\" or \"Step up\"")
        var title: String

        @Guide(description: "Exactly what to do, as short as possible, such as \"21.25 kg × 4 sets of 8\"")
        var target: String

        @Guide(description: "One sentence saying why")
        var reason: String

        @Guide(description: "Zero, one or two tags that truly fit this choice")
        var tags: [BriefTag]
    }
}
