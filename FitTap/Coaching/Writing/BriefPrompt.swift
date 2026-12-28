import Foundation

/// What the cloud model is told when it analyses an exercise.
///
/// The answer is kept short and always in the same shape (`BriefCopy`), so
/// the same exercise can be given to several models and their answers
/// compared part for part: a six-sentence analysis, then one choice for
/// each of three slots (recommended, harder, alternative), each with a
/// name, a target, a reason and tags.
///
/// The first sentence always says how far the load has come and over how
/// long ("from 20 kg to 27.5 kg per side over 7 weeks"), because that is
/// the one line that tells the reader at once whether it is going well.
///
/// It asks for an analysis, not a retelling. The first version got back
/// "you started on Oct 21 with… then on Oct 30 you…", which only repeats
/// the session list the user has just come from. What they can't see
/// there is the pattern: how fast the load is rising, which size of step
/// went through, whether it is getting easier. That is what is asked for,
/// with dates and session-by-session accounts ruled out by name.
///
/// Unlike everywhere else in the coach, the model picks the choices and
/// their numbers itself here. That is on purpose, to see how each model
/// judges the same history. It is for comparing models in debug builds,
/// not something a user should act on: nothing checks those numbers.
///
/// The sessions are written out as plain lines with units, and the
/// useful sums (how many sessions, over how many weeks, how far it has
/// come, the best so far) are handed over ready-made, so the model has no
/// reason to work one out for itself.
///
/// What counts as progress depends on the kind of exercise, so the facts
/// are written differently for each: a weighted lift by its weight, a
/// bodyweight exercise by its reps (with any added weight noted), a hold
/// by its time. The model is told which kind it is looking at and how
/// that kind moves forward.
enum BriefPrompt {
    static let instructions = """
        You are a strength coach looking at one exercise from a person's training log.

        The "Kind" line says what sort of exercise it is. Adapt everything you write to it:
        - A weighted lift moves forward through more weight or more reps.
        - A bodyweight exercise moves forward through more reps per set, then more sets, then added weight.
        - A hold moves forward through longer time.

        Fill in:
        - analysis: one paragraph of 6 sentences.
          Sentence 1: how far it has come, taken from the "Progress" line: from what to what, how much that is, \
        over how long, and whether that is good progress. For example: "Your load has risen from 20 kg to 27.5 kg \
        per side over 7 weeks, which is good progress." For a bodyweight exercise speak of reps, for a hold of time. \
        When the line says "no change", say plainly that it has held at that level; do not write "from 32 to 32".
          Sentences 2 and 3: what the sets, the reps or times, the missed or failed sets and the effort ratings show: \
        what went through, what didn't, and how hard it feels now. For a weighted lift take this from the \
        "At each weight" lines.
          Sentences 4 to 6: your own read as a coach, in your own words. What is driving the progress or holding it \
        back, what would help it move forward from here (rest between sets, form, consistency, how often it is \
        trained, when to push and when to wait), and why. Tie each point to what the log shows. Don't repeat the \
        three choices below; this is the thinking behind them.
        - Three choices for the next sessions, one for each slot:
          recommended: what you would do. It may be repeating the same weight and reps, stepping up, or adding a rep.
          harder: a harder option than the recommended one: more weight, or the same weight for more reps. \
        When you recommend waiting, this is stepping up now; when you recommend a step, this is a bigger one.
          alternative: a different option that is not harder than the harder one. When it is going well \
        (sets finished, effort easy or medium), give a sideways way to progress, such as adding a rep instead of weight. \
        Suggest dropping to a lighter weight only when it is going badly: missed or failed sets in the last \
        two sessions, or both of them felt hard.
          For each of the three:
          title: two to four words naming the move, such as "Repeat the weight", "Step up" or "Drop back".
          target: exactly what to do, as short as possible: "21.25 kg × 4 sets of 8", "4 sets of 9 reps", \
        "3 holds of 60 seconds".
          weight: the same weight as in the target, as a number of kg; 0 when the choice uses no weight.
          reps: the same reps per set as in the target, as a whole number; 0 when the choice is measured in time.
          reason: one sentence saying why.
          tags: zero, one or two that truly fit: bestForStrength, bestForMuscle, aggressive (the fastest step, \
        most likely to end in missed sets), safest (the step least likely to go wrong). \
        Leave it empty when none fits; do not tag for the sake of it.

        Rules:
        - Analyse, don't retell. The person has just seen every session on the previous screen. \
        Never walk through the sessions one by one, never say when they started or what happened on which day, \
        and use no dates.
        - Plain words in every field: no greeting, no headings, no bold, no emoji, no list numbers.
        - Speak to the person as "you". Be calm and direct.
        - Base everything on the sessions and numbers you are given. Take totals from the summary as written; \
        do not work out percentages or other figures of your own.
        - Say only what the lines show. Do not turn two sessions into a rule about all of them.
        - A missed or failed set is only that; you don't know how many reps were done in it.
        - Nothing about diet, injury or health.
        """

    /// The request for one analysis: the kind of exercise, the ready-made
    /// sums, what happened at each weight (weighted lifts only), then
    /// every session, oldest first.
    static func prompt(for facts: BriefFacts) -> String {
        let kind = facts.kind
        var lines = [
            "Exercise: \(facts.exerciseName)" + (facts.loadNote.map { " (weights are \($0))" } ?? ""),
            "Kind: \(name(of: kind))",
            "Today: \(day(.now))",
            "",
            "Summary:",
        ]
        lines += summary(of: facts.history, kind: kind).map { "- \($0)" }
        if isWeighted(kind) {
            lines += ["", "At each weight, in order:"]
            lines += stints(of: facts.history).map { "- \($0)" }
        }
        lines += ["", "Sessions, oldest first:"]
        lines += facts.history.reversed().map { line($0, kind: kind) }
        return lines.joined(separator: "\n")
    }

    /// Cardio isn't logged in sets, so it never reaches here; it is treated
    /// as weighted only so the switch has an answer for it.
    private static func isWeighted(_ kind: ExerciseKind) -> Bool {
        kind == .weightlifting || kind == .cardio
    }

    private static func name(of kind: ExerciseKind) -> String {
        switch kind {
        case .weightlifting, .cardio: "a weighted lift, measured by its weight and reps"
        case .bodyweight: "a bodyweight exercise, measured by its reps (added weight is noted when it was used)"
        case .hold: "a hold, measured by its time in seconds"
        }
    }

    /// The sums an analysis is likely to want, so the model never has to
    /// work one out: how many sessions over how long, how far it has come
    /// ("from 20 kg to 27.5 kg, up 7.5 kg"), the first session, and the
    /// best so far.
    private static func summary(of history: [ExerciseSessionLog], kind: ExerciseKind) -> [String] {
        guard let latest = history.first, let first = history.last else { return [] }
        var lines = ["Sessions logged: \(history.count)"]
        let days = Calendar.current.dateComponents([.day], from: first.date, to: latest.date).day ?? 0
        let span = days >= 14 ? "\(days / 7) weeks" : "\(days) days"
        lines.append("From the first session to the latest: \(span)")
        if let progress = progress(from: first, to: latest, kind: kind) {
            lines.append("Progress: \(progress), over \(span)")
        }
        lines.append("First session: \(line(first, kind: kind))")
        if let best = best(in: history, kind: kind) {
            lines.append(best)
        }
        return lines
    }

    /// How far the exercise has come between its first and latest session,
    /// in the measure that fits its kind: weight, total reps, or the
    /// longest hold.
    private static func progress(from first: ExerciseSessionLog, to latest: ExerciseSessionLog, kind: ExerciseKind) -> String? {
        switch kind {
        case .weightlifting, .cardio:
            guard let from = load(of: first), let to = load(of: latest) else { return nil }
            return "from \(weight(from)) in the first session to \(weight(to)) in the latest, \(change(to - from, unit: "kg"))"
        case .bodyweight:
            let from = totalReps(in: first), to = totalReps(in: latest)
            return "from \(from) reps finished in the first session to \(to) reps finished in the latest, \(change(Double(to - from), unit: "reps"))"
        case .hold:
            let from = longestHold(in: first), to = longestHold(in: latest)
            return "longest hold from \(from) seconds in the first session to \(to) seconds in the latest, \(change(Double(to - from), unit: "seconds"))"
        }
    }

    /// "up 7.5 kg", "down 2 reps" or "no change".
    private static func change(_ amount: Double, unit: String) -> String {
        if amount > 0 {
            "up \(LoadDisplayFormatter.trimmed(amount)) \(unit)"
        } else if amount < 0 {
            "down \(LoadDisplayFormatter.trimmed(-amount)) \(unit)"
        } else {
            "no change"
        }
    }

    /// The best so far, as a line: the heaviest finished set, the most
    /// reps in one set, or the longest hold.
    private static func best(in history: [ExerciseSessionLog], kind: ExerciseKind) -> String? {
        switch kind {
        case .weightlifting, .cardio:
            let best = history
                .compactMap { log in log.bestSet.map { (set: $0, date: log.date) } }
                .max { $0.set.rank < $1.set.rank }
            guard let best, let bestWeight = best.set.weight else { return nil }
            return "Heaviest finished set: \(weight(bestWeight)) for \(best.set.reps) reps, on \(day(best.date))"
        case .bodyweight:
            let best = history
                .flatMap { log in log.sets.filter { !$0.failed }.map { (reps: $0.reps, date: log.date) } }
                .max { $0.reps < $1.reps }
            return best.map { "Most reps in one set: \($0.reps), on \(day($0.date))" }
        case .hold:
            let best = history
                .map { (seconds: longestHold(in: $0), date: $0.date) }
                .max { $0.seconds < $1.seconds }
            return best.map { "Longest hold: \($0.seconds) seconds, on \(day($0.date))" }
        }
    }

    /// The reps of the sets that were finished. A failed set adds nothing:
    /// its number can't be trusted as "how many were done", since some
    /// people leave the planned reps on it and only mark it failed.
    private static func totalReps(in log: ExerciseSessionLog) -> Int {
        log.sets.filter { !$0.failed }.reduce(0) { $0 + $1.reps }
    }

    /// The longest hold that was finished, in seconds.
    private static func longestHold(in log: ExerciseSessionLog) -> Int {
        Int(log.sets.filter { !$0.failed }.compactMap(\.duration).max() ?? 0)
    }

    /// What happened at each weight, one line per stretch of sessions at
    /// it, oldest first: "22.5 kg, 2 sessions: 2 of the sets missed; then
    /// every set finished, felt hard".
    ///
    /// This is the pattern, found by Swift so the model doesn't have to.
    /// Asked to find it themselves from the session list, the models
    /// sometimes read it backwards ("the jump went through cleanly", when
    /// it was the jump that cost the missed sets) or stretched two weights
    /// into a rule about all of them. Grouped like this there is nothing
    /// left to infer: each weight's sessions sit side by side.
    private static func stints(of history: [ExerciseSessionLog]) -> [String] {
        var stints: [(load: Double?, sessions: [ExerciseSessionLog])] = []
        for log in history.reversed() {
            let load = load(of: log)
            if let last = stints.indices.last, stints[last].load == load {
                stints[last].sessions.append(log)
            } else {
                stints.append((load, [log]))
            }
        }
        return stints.map { stint in
            let name = stint.load.map { weight($0) } ?? "no weight"
            let count = stint.sessions.count == 1 ? "1 session" : "\(stint.sessions.count) sessions"
            let outcomes = stint.sessions.map { outcome(of: $0) }.joined(separator: "; then ")
            return "\(name), \(count): \(outcomes)"
        }
    }

    /// The weight a session is counted at: the one every set used, or the
    /// top set's when the sets differ.
    private static func load(of log: ExerciseSessionLog) -> Double? {
        log.straightWeight ?? log.topSet?.weight
    }

    /// "every set finished, felt hard" or "2 of the sets missed".
    private static func outcome(of log: ExerciseSessionLog) -> String {
        let missed = log.missedSetCount
        let result = missed == 0 ? "every set finished" : "\(missed) of the sets missed"
        return result + (log.effort.map { ", felt \($0.rawValue)" } ?? "")
    }

    /// One session as a line, written the way its kind is measured:
    /// "Aug 24: 22.5 kg, 4 sets of 6, every set finished, felt hard" for a
    /// lift; "Aug 24: 3 sets, reps per set 12, 10, 8 (30 reps finished),
    /// felt hard" for a bodyweight exercise; "Aug 24: 3 holds, in seconds:
    /// 60, 45, 45" for a hold.
    ///
    /// A lift is planned at one number of reps, so a set under it counts
    /// as missed. A bodyweight exercise or a hold has no such target:
    /// 12, 10, 8 is a normal session, not two missed sets. So for those
    /// every set is listed as it was done. A set the user marked failed is
    /// written as the word "failed" in its place, never as a number, and
    /// is left out of the total: "8, 8, failed, failed (16 reps finished)".
    private static func line(_ log: ExerciseSessionLog, kind: ExerciseKind) -> String {
        let effort = log.effort.map { ", felt \($0.rawValue)" } ?? ""
        switch kind {
        case .weightlifting, .cardio:
            let load = load(of: log).map { weight($0) } ?? "no weight"
            return "\(day(log.date)): \(load), \(log.sets.count) sets of \(log.targetReps), \(outcome(of: log))"
        case .bodyweight:
            let reps = log.sets.map { $0.failed ? "failed" : String($0.reps) }.joined(separator: ", ")
            let added = log.sets.compactMap(\.weight).max().flatMap { $0 > 0 ? ", with \(weight($0)) added" : nil } ?? ""
            return "\(day(log.date)): \(log.sets.count) sets, reps per set \(reps) (\(totalReps(in: log)) reps finished)\(added)\(effort)"
        case .hold:
            let seconds = log.sets.map { $0.failed ? "failed" : String(Int($0.duration ?? 0)) }.joined(separator: ", ")
            return "\(day(log.date)): \(log.sets.count) holds, in seconds: \(seconds)\(effort)"
        }
    }

    private static func weight(_ value: Double) -> String {
        "\(LoadDisplayFormatter.trimmed(value)) kg"
    }

    private static func day(_ date: Date) -> String {
        date.formatted(.dateTime.month(.abbreviated).day().year())
    }
}
