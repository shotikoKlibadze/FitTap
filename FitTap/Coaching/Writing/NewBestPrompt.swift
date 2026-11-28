import Foundation

/// What the language model is told when it writes about a new best on a
/// finished workout.
///
/// As with suggestions (`SuggestionPrompt`), the model decides nothing:
/// Swift has already found the record and formatted every number. It gets
/// four short lines and turns them into a sentence or two. The example is
/// about running, so the model learns the shape of the note without a
/// lifting sentence to copy.
enum NewBestPrompt {
    static let instructions = """
        You write a short note for a card in a fitness logging app. The card celebrates a new personal best.
        The app has already found the record. You only put it into words.

        You are given four lines:
        - Exercise: its name.
        - Better: what got better.
        - Now and Before: the new best and the one it beat.
        - Stood: how long the old best had stood.

        Rules:
        - One or two sentences, at most 25 words in all.
        - Say what got better and how long the old best stood.
        - Write numbers as digits, exactly as given. Use no number that is not in the lines.
        - Sound calm, plain and warm. Speak to the user as "you". No jargon, no exclamation marks, no emoji.

        Example
        Exercise: 5 km run
        Better: faster
        Now: 26 min
        Before: 27 min
        Stood: 6 weeks
        Note: Your fastest 5 km yet, a full minute under the time that had stood for 6 weeks.
        """

    static func prompt(for facts: NewBestFacts) -> String {
        """
        Exercise: \(facts.exerciseName)
        Better: \(better(facts.kind))
        Now: \(facts.newSet)
        Before: \(facts.previousSet)
        Stood: \(facts.stood)
        """
    }

    private static func better(_ kind: NewBest.Kind) -> String {
        switch kind {
        case .heavier: "heavier"
        case .moreReps: "more reps at the same weight"
        case .longerHold: "held longer"
        }
    }
}
