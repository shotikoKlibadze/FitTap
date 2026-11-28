import FoundationModels

/// The words the language model writes about one new best: a sentence or
/// two under the card's numbers. Filled directly by guided generation, so
/// nothing has to be parsed.
@Generable
struct NewBestCopy {
    @Guide(description: "One or two plain sentences, at most 25 words: what got better and how long the old best stood")
    var note: String
}
