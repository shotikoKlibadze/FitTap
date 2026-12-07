import Foundation

/// The cloud models a coach's brief can be written by, while they are
/// being compared.
///
/// It exists so the same exercise can be analysed by each model in turn
/// and the answers set side by side. Once one is settled on (or Apple's
/// cloud model takes over), the choice goes away and `standard` is all
/// that's left.
enum CoachCloudModelChoice: String, CaseIterable, Hashable, Sendable {
    case opus
    case sonnet
    case haiku

    /// The one used when nobody picked: the cheapest, and the closest in
    /// strength to Apple's cloud model, so the fairest preview of it.
    static let standard = CoachCloudModelChoice.haiku

    /// As a person says it: "Opus 5.5".
    var title: String {
        switch self {
        case .opus: "Opus 5.5"
        case .sonnet: "Sonnet 5.5"
        case .haiku: "Haiku 5.5"
        }
    }

    /// As the Claude API names it; used in debug output and saved samples.
    var modelID: String {
        switch self {
        case .opus: "claude-opus-5-5"
        case .sonnet: "claude-sonnet-5-5"
        case .haiku: "claude-haiku-5-5"
        }
    }
}
