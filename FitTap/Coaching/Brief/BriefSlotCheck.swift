import Foundation

/// Checks that the model put the right kind of choice in each slot.
///
/// The shape guarantees there are three choices in three named places.
/// What it can't guarantee is that the one in "harder" really is harder.
/// The numbers can be checked, though, and this does:
///
/// - The harder choice has to be harder than the recommended one: more
///   weight, or the same weight for more reps.
/// - The alternative must not be harder than the harder one.
/// - The alternative may only drop below the current weight when the
///   exercise is going badly: a missed set in either of the last two
///   sessions, or both of them rated hard. A lighter weight after clean,
///   comfortable sessions is advice nobody needs.
///
/// For now a broken rule is only reported to the debug console and the
/// brief is shown as written, while models are being compared.
enum BriefSlotCheck {
    /// - Returns: one sentence per broken rule; empty when every slot
    ///   holds, or when a choice has no numbers to compare.
    static func problems(in brief: Brief, history: [ExerciseSessionLog]) -> [String] {
        var problems: [String] = []
        let recommended = brief.choices.first { $0.slot == .recommended }
        let harder = brief.choices.first { $0.slot == .harder }
        let alternative = brief.choices.first { $0.slot == .alternative }

        if let recommended, let harder, !isHarder(harder, than: recommended) {
            problems.append("the harder choice (\(harder.target)) is not harder than the recommended one (\(recommended.target))")
        }
        if let harder, let alternative, isHarder(alternative, than: harder) {
            problems.append("the alternative (\(alternative.target)) is harder than the harder choice (\(harder.target))")
        }
        if
            let alternative,
            let weight = alternative.weight,
            let current = history.first?.straightWeight,
            weight < current,
            !isStruggling(history)
        {
            problems.append("the alternative drops back (\(alternative.target)) although the last two sessions had no missed sets and weren't both hard")
        }
        return problems
    }

    /// More weight, or the same weight for more reps. A choice without a
    /// weight counts as zero, so reps decide for bodyweight exercises.
    private static func isHarder(_ choice: BriefChoice, than other: BriefChoice) -> Bool {
        let weight = choice.weight ?? 0, otherWeight = other.weight ?? 0
        if weight != otherWeight { return weight > otherWeight }
        return (choice.reps ?? 0) > (other.reps ?? 0)
    }

    /// A missed set in either of the last two sessions, or both rated hard.
    private static func isStruggling(_ history: [ExerciseSessionLog]) -> Bool {
        let recent = history.prefix(2)
        return recent.contains { $0.missedSetCount > 0 }
            || (recent.count == 2 && recent.allSatisfy { $0.effort == .hard })
    }
}
