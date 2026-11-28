import Foundation

/// The fixed words for a new best: what the card says when the language
/// model can't write (not available, refused, or broke off). Plain and
/// always right, since every number comes straight from the facts.
enum NewBestWording {
    static func text(for facts: NewBestFacts) -> String {
        let what = switch facts.kind {
        case .heavier: "Your heaviest \(facts.exerciseName) yet"
        case .moreReps: "More reps than ever at this weight on \(facts.exerciseName)"
        case .longerHold: "Your longest \(facts.exerciseName) yet"
        }
        return "\(what), up from \(facts.previousSet). The old best had stood for \(facts.stood)."
    }
}
