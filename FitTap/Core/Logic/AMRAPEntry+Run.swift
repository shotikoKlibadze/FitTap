import Foundation

/// Doing an AMRAP block: starting its clock, counting rounds, and settling
/// on the result. Each step is one change to the block, so whoever owns it
/// saves once.
extension AMRAPEntry {
    /// Where the block stands at `now`.
    enum Phase: Hashable {
        /// Not started, nothing logged.
        case ready
        /// The clock is running, with this much left.
        case running(secondsLeft: TimeInterval)
        case paused(secondsLeft: TimeInterval)
        /// The clock has stopped and the rounds await a confirm.
        case settling(Settling)
        /// Logged.
        case done(rounds: Int)
    }

    /// Why the rounds are being settled.
    enum Settling: Hashable {
        case timeUp
        case endedEarly
        case withoutTimer
    }

    func phase(at now: Date) -> Phase {
        guard let run else {
            return rounds.map { .done(rounds: $0) } ?? .ready
        }
        if let endsAt = run.endsAt {
            let left = endsAt.timeIntervalSince(now)
            return left > 0 ? .running(secondsLeft: left) : .settling(.timeUp)
        }
        if let secondsLeft = run.secondsLeft {
            return .paused(secondsLeft: secondsLeft)
        }
        return .settling(run.isTimed ? .endedEarly : .withoutTimer)
    }

    /// Starts the clock at the block's full time, with no rounds yet.
    mutating func start(at now: Date) {
        rounds = nil
        run = AMRAPRun(endsAt: now.addingTimeInterval(TimeInterval(minutes * 60)), isTimed: true)
    }

    /// Skips the clock and goes straight to settling the rounds, starting
    /// on `rounds` — last time's result is the likeliest answer.
    mutating func logWithoutTimer(startingAt rounds: Int) {
        self.rounds = nil
        run = AMRAPRun(rounds: max(rounds, 0), isTimed: false)
    }

    /// One more round, or one fewer (never below zero).
    mutating func changeRounds(by amount: Int) {
        guard let current = run?.rounds else { return }
        run?.rounds = max(current + amount, 0)
    }

    mutating func pause(at now: Date) {
        guard let endsAt = run?.endsAt else { return }
        run?.secondsLeft = max(endsAt.timeIntervalSince(now), 0)
        run?.endsAt = nil
    }

    mutating func resume(at now: Date) {
        guard let secondsLeft = run?.secondsLeft else { return }
        run?.endsAt = now.addingTimeInterval(secondsLeft)
        run?.secondsLeft = nil
    }

    /// Stops the clock before it runs out; the rounds counted so far stay.
    mutating func endEarly() {
        run?.endsAt = nil
        run?.secondsLeft = nil
    }

    /// Takes the counted rounds as the block's result.
    mutating func confirm() {
        guard let run else { return }
        rounds = run.rounds
        self.run = nil
    }

    /// Reopens a logged result to correct it.
    mutating func reopen() {
        guard let rounds else { return }
        run = AMRAPRun(rounds: rounds, isTimed: false)
        self.rounds = nil
    }

    /// Back to planned: nothing counted, nothing logged.
    mutating func resetRun() {
        run = nil
        rounds = nil
    }

    /// Whether `other` is the same AMRAP: the same time and the same moves,
    /// reps and loads in the same order. Only then are two results
    /// comparable.
    func hasSameRecipe(as other: AMRAPEntry) -> Bool {
        minutes == other.minutes
            && moves.map(\.exerciseID) == other.moves.map(\.exerciseID)
            && moves.map(\.reps) == other.moves.map(\.reps)
            && moves.map(\.weight) == other.moves.map(\.weight)
    }
}
