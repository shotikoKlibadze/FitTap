import Foundation

/// Finds numbers in a brief that nobody gave the model.
///
/// The model is told to use only the numbers in its facts. This checks
/// that it did, and for now only reports what it finds to the debug
/// console; the text is shown either way. The check: every number in the finished story has to appear
/// somewhere in the facts it was sent. "You moved from 15 to 17.5 kg"
/// passes when both were in the facts; "to 18 kg" fails, because 18 was
/// never there.
///
/// It is deliberately strict and a little blunt. A true number the model
/// worked out for itself ("5 kg more than in July") fails too, since it
/// isn't in the facts as written. That is why `BriefPrompt` hands over the
/// useful sums ready-made: the model should never need to calculate.
enum BriefNumberCheck {
    /// - Returns: the numbers in `story` that don't appear in `facts`, in
    ///   the order they occur; empty when the story is clean.
    static func unknownNumbers(in story: String, facts: String) -> [String] {
        let known = Set(numbers(in: facts))
        // "1." at the start of a line numbers a choice; it isn't a claim.
        let claims = story.replacing(/(?m)^\s*\d+\.\s/, with: "")
        return numbers(in: claims).filter { !known.contains($0) }
    }

    /// Every number in the text, written one way: "22,5" and "22.50" both
    /// become "22.5", so the same value always compares equal.
    private static func numbers(in text: String) -> [String] {
        text.matches(of: /\d+(?:[.,]\d+)?/).compactMap { match in
            Double(match.output.replacing(",", with: ".")).map { String($0) }
        }
    }
}
