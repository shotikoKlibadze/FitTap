import Foundation

/// The three places a choice can take on a coach's brief. Each place has
/// one meaning, the same on every brief, so its letter and colour always
/// say the same thing.
enum BriefSlot: CaseIterable, Hashable, Sendable {
    /// What the coach would do: repeat, step up, add a rep. Card A, gold.
    case recommended
    /// The harder option: a bigger step, or stepping up now when the
    /// recommended choice says wait. Card B, red.
    case harder
    /// The other way that fits the situation: a sideways way to progress
    /// when it's going well, dropping back when it isn't. Card C, green.
    case alternative
}
