import Foundation

/// What the top card of a finished workout shows: how long it took, the
/// heart rate and calories Health recorded, and how hard it felt. A number
/// that doesn't exist (no sensor, no permission, nothing rated) is nil: a
/// health number then reads "–", and an unrated effort is left out.
struct WorkoutHeroItem: Hashable {
    let minutes: Int
    /// Beats per minute.
    let averageHeartRate: Int?
    /// Beats per minute.
    let peakHeartRate: Int?
    /// Active kilocalories.
    let activeEnergy: Int?
    /// 1…10, from the exercises' ratings.
    let effortScore: Int?
    /// "From your Watch", "From your iPhone"; nil without health numbers.
    let source: String?

    /// Apple's 1–10 bands, as FeaturePlanning maps them: 1–4 Easy, 5–6
    /// Medium, 7–10 Hard.
    var effortTitle: String? {
        effortScore.map { score in
            switch score {
            case ...4: "Easy"
            case 5...6: "Medium"
            default: "Hard"
            }
        }
    }

    /// The workout's effort on Apple's 1–10 scale, from how its exercises
    /// were rated: Easy counts 3, Medium 6, Hard 8, averaged. Nil when none
    /// was rated.
    static func effortScore(of efforts: [Effort]) -> Int? {
        guard !efforts.isEmpty else { return nil }
        let total = efforts.reduce(0) { sum, effort in
            let points = switch effort {
            case .easy: 3
            case .medium: 6
            case .hard: 8
            }
            return sum + points
        }
        return min(10, max(1, Int((Double(total) / Double(efforts.count)).rounded())))
    }
}

#if DEBUG
extension WorkoutHeroItem {
    static let sample = WorkoutHeroItem(minutes: 52, averageHeartRate: 128, peakHeartRate: 164, activeEnergy: 320, effortScore: 7, source: "From your Watch")
    /// No Watch, nothing rated: just the time.
    static let timeOnly = WorkoutHeroItem(minutes: 52, averageHeartRate: nil, peakHeartRate: nil, activeEnergy: nil, effortScore: nil, source: nil)
}
#endif
