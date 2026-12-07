import Foundation

/// What the cloud model is told when it analyses an exercise.
///
/// The answer is kept short and always in the same order, so the same
/// exercise can be given to several models and their answers compared
/// line for line: five sentences on how it has gone, then three choices
/// for what to do next. It is still plain text; the order is asked for in
/// words, not enforced.
///
/// Unlike everywhere else in the coach, the model picks the choices and
/// their numbers itself here. That is on purpose, to see how each model
/// judges the same history. It is for comparing models in debug builds,
/// not something a user should act on: nothing checks those numbers.
///
/// The sessions are written out as plain lines with units, and the
/// useful sums (how many sessions, over how many weeks, the first and
/// the heaviest) are handed over ready-made, so the model has no reason
/// to work one out for itself.
enum BriefPrompt {
    static let instructions = """
        You are a strength coach looking at one exercise from a person's training log.

        Write plain text in exactly this order:
        - One paragraph of 5 sentences on how their progression has gone.
        - Then the line "What next:" by itself.
        - Then 3 numbered choices for the next sessions, the most likely first. \
        Each is one sentence: the weight and reps to do, and why.

        Rules:
        - Nothing else: no greeting, no closing line, no headings, no bold, no emoji.
        - Speak to the person as "you". Be calm and direct.
        - Describe the past using only the sessions and numbers you are given.
        - A missed set is only "missed"; you don't know how many reps were done in it.
        - Nothing about diet, injury or health.
        """

    /// The request for one analysis: the ready-made sums, then every
    /// session, oldest first.
    static func prompt(for facts: BriefFacts) -> String {
        var lines = [
            "Exercise: \(facts.exerciseName)" + (facts.loadNote.map { " (weights are \($0))" } ?? ""),
            "Today: \(day(.now))",
            "",
            "Summary:",
        ]
        lines += summary(of: facts.history).map { "- \($0)" }
        lines += ["", "Sessions, oldest first:"]
        lines += facts.history.reversed().map(line)
        return lines.joined(separator: "\n")
    }

    /// The sums an analysis is likely to want, so the model never has to
    /// work one out: how many sessions over how long, the first one, and
    /// the heaviest finished set.
    private static func summary(of history: [ExerciseSessionLog]) -> [String] {
        guard let latest = history.first, let first = history.last else { return [] }
        var lines = ["Sessions logged: \(history.count)"]
        let days = Calendar.current.dateComponents([.day], from: first.date, to: latest.date).day ?? 0
        if days >= 14 {
            lines.append("From the first session to the latest: \(days / 7) weeks")
        }
        lines.append("First session: \(line(first))")
        let best = history
            .compactMap { log in log.bestSet.map { (set: $0, date: log.date) } }
            .max { $0.set.rank < $1.set.rank }
        if let best, let bestWeight = best.set.weight {
            lines.append("Heaviest finished set: \(weight(bestWeight)) for \(best.set.reps) reps, on \(day(best.date))")
        }
        return lines
    }

    /// One session as a line: "Aug 24: 22.5 kg, 4 sets of 6, every set
    /// finished, felt hard".
    private static func line(_ log: ExerciseSessionLog) -> String {
        let load = (log.straightWeight ?? log.topSet?.weight).map(weight) ?? "no weight"
        let missed = log.missedSetCount
        let outcome = missed == 0 ? "every set finished" : "\(missed) of the sets missed"
        let effort = log.effort.map { ", felt \($0.rawValue)" } ?? ""
        return "\(day(log.date)): \(load), \(log.sets.count) sets of \(log.targetReps), \(outcome)\(effort)"
    }

    private static func weight(_ value: Double) -> String {
        "\(LoadDisplayFormatter.trimmed(value)) kg"
    }

    private static func day(_ date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day().year())
    }
}
