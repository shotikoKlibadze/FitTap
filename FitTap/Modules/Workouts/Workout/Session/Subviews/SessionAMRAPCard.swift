import DesignSystem
import SwiftUI

/// An AMRAP block while working out. The card's content follows the block:
/// the round and a Start button; then the counter (`AMRAPCounter`); then
/// the rounds to confirm (`AMRAPRoundsStepper`); then the result, with "How
/// did it feel?" tucked under the card as on a finished exercise.
///
/// Every tap changes the block through the binding (see
/// `AMRAPEntry+Run`), so the owner saves it like a checked set.
struct SessionAMRAPCard: View {
    /// The block's time and moves, worded.
    let item: AMRAPCardItem
    @Binding var workoutExercise: WorkoutExercise
    /// The result the last time this same AMRAP was done; nil the first time.
    var previousRounds: Int?
    /// A rating was picked — the owner moves on to the next exercise.
    var onRated: () -> Void = {}

    /// Bumped a minute before the clock runs out, and when it does.
    @State private var lastMinuteAlerts = 0
    @State private var timeUpAlerts = 0

    var body: some View {
        VStack(spacing: 0) {
            // Only a running clock needs a tick: it also flips the card to
            // "Time's up" by itself.
            Group {
                if amrap.run?.endsAt != nil {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        card(amrap.phase(at: context.date))
                    }
                } else {
                    card(amrap.phase(at: .now))
                }
            }
            .zIndex(1)

            if amrap.rounds != nil {
                RatingStrip(
                    prompt: "How did it feel?",
                    options: Effort.ratingOptions,
                    selectedID: $workoutExercise.effort.ratingID,
                )
                .padding(.horizontal, RatingStrip.sideInset)
                .padding(.top, -RatingStrip.cardOverlap)
                .transition(.move(edge: .top))
            }
        }
        .animation(.spring(duration: 0.4), value: amrap.rounds != nil)
        .sensoryFeedback(.impact(weight: .heavy), trigger: amrap.run?.rounds)
        .sensoryFeedback(.warning, trigger: lastMinuteAlerts)
        .sensoryFeedback(.success, trigger: timeUpAlerts)
        .task(id: amrap.run?.endsAt) {
            await alertOnTheClock()
        }
        .onChange(of: workoutExercise.effort) { _, effort in
            if effort != nil { onRated() }
        }
    }

    private var amrap: AMRAPEntry {
        workoutExercise.amrap ?? AMRAPEntry()
    }

    private func card(_ phase: AMRAPEntry.Phase) -> some View {
        VStack(spacing: 0) {
            header(phase)
            switch phase {
            case .ready:
                ready
            case .running(let secondsLeft):
                counter(secondsLeft: secondsLeft, isPaused: false)
            case .paused(let secondsLeft):
                counter(secondsLeft: secondsLeft, isPaused: true)
            case .settling:
                settle
            case .done(let rounds):
                done(rounds: rounds)
            }
        }
        .elevatedSurface(in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    // MARK: - Header

    private func header(_ phase: AMRAPEntry.Phase) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(title(phase))
                .font(FTFonts.headline)
                .foregroundStyle(FTColors.textPrimary)
            Spacer(minLength: 0)
            switch phase {
            case .settling:
                caption("AMRAP · \(item.time)")
            case .done:
                Button("Change", action: reopen)
                    .font(FTFonts.footnoteSemibold)
                    .foregroundStyle(FTColors.textSecondary)
                    .buttonStyle(.press)
            case .ready, .running, .paused:
                if let previousRounds {
                    caption("Last: \(Self.roundsText(previousRounds))")
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 14)
        .padding(.bottom, 12)
    }

    private func title(_ phase: AMRAPEntry.Phase) -> String {
        switch phase {
        case .settling(.timeUp): "Time's up"
        case .settling(.endedEarly): "Ended early"
        case .settling(.withoutTimer): "How many rounds?"
        case .ready, .running, .paused, .done: "AMRAP · \(item.time)"
        }
    }

    private func caption(_ text: String) -> some View {
        Text(text)
            .font(FTFonts.footnote)
            .foregroundStyle(FTColors.textSecondary)
    }

    // MARK: - Ready

    private var ready: some View {
        VStack(spacing: 14) {
            Rectangle()
                .fill(FTColors.divider)
                .frame(height: 1)
                .padding(.horizontal, -14)

            VStack(alignment: .leading, spacing: 12) {
                ForEach(item.moves) { move in
                    HStack(alignment: .firstTextBaseline, spacing: 10) {
                        Text(move.reps)
                            .frame(width: 34, alignment: .leading)
                        Text(move.name)
                        Spacer(minLength: 0)
                        if let load = move.loadText {
                            caption(load)
                        }
                    }
                    .font(FTFonts.bodySemibold)
                    .foregroundStyle(FTColors.textPrimary)
                }
            }
            .padding(.horizontal, 2)

            PillButton(title: "Start", action: start)

            Button("Log without timer", action: logWithoutTimer)
                .font(FTFonts.subheadlineSemibold)
                .foregroundStyle(FTColors.textSecondary)
                .frame(height: 32)
                .buttonStyle(.press)
        }
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
        .transition(.opacity)
    }

    // MARK: - Counting and settling

    private func counter(secondsLeft: TimeInterval, isPaused: Bool) -> some View {
        AMRAPCounter(
            secondsLeft: secondsLeft,
            isPaused: isPaused,
            rounds: amrap.run?.rounds ?? 0,
            roundLine: item.roundLine,
            onAddRound: { changeRounds(by: 1) },
            onUndo: { changeRounds(by: -1) },
            onTogglePause: { isPaused ? resume() : pause() },
            onEndEarly: { endEarly() },
        )
        .padding(.horizontal, 14)
        .padding(.bottom, 12)
        .transition(.opacity)
    }

    private var settle: some View {
        AMRAPRoundsStepper(
            rounds: amrap.run?.rounds ?? 0,
            onStep: { changeRounds(by: $0) },
            onConfirm: { confirm() },
        )
        .padding(.horizontal, 14)
        .padding(.bottom, 14)
        .transition(.opacity)
    }

    // MARK: - Done

    private func done(rounds: Int) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(Self.roundsText(rounds))
                .font(FTFonts.title2Bold)
                .foregroundStyle(FTColors.textPrimary)
            Spacer(minLength: 0)
            if let previousRounds {
                Text(Self.comparison(rounds, to: previousRounds))
                    .font(FTFonts.footnoteSemibold)
                    .foregroundStyle(rounds > previousRounds ? FTColors.greenAccent : FTColors.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.bottom, 16)
        .transition(.opacity)
    }

    // MARK: - Actions

    private func change(_ animation: Animation? = .smooth(duration: 0.3), _ body: (inout AMRAPEntry) -> Void) {
        guard var amrap = workoutExercise.amrap else { return }
        body(&amrap)
        withAnimation(animation) { workoutExercise.amrap = amrap }
    }

    private func start() { change { $0.start(at: .now) } }
    private func logWithoutTimer() { change { $0.logWithoutTimer(startingAt: previousRounds ?? 0) } }
    private func changeRounds(by amount: Int) { change { $0.changeRounds(by: amount) } }
    private func pause() { change { $0.pause(at: .now) } }
    private func resume() { change { $0.resume(at: .now) } }
    private func endEarly() { change { $0.endEarly() } }
    private func confirm() { change { $0.confirm() } }

    /// Back to the rounds stepper; the rating goes with the old result.
    private func reopen() {
        var changed = workoutExercise
        changed.amrap?.reopen()
        changed.effort = nil
        withAnimation(.smooth(duration: 0.3)) { workoutExercise = changed }
    }

    /// One buzz with a minute to go, one when time is up. Restarts whenever the clock's end moves (start,
    /// pause, resume), and stops with it.
    private func alertOnTheClock() async {
        guard let endsAt = amrap.run?.endsAt else { return }
        let untilLastMinute = endsAt.timeIntervalSinceNow - 60
        if untilLastMinute > 0 {
            guard (try? await Task.sleep(for: .seconds(untilLastMinute))) != nil else { return }
            lastMinuteAlerts += 1
        }
        let untilEnd = endsAt.timeIntervalSinceNow
        guard untilEnd > 0, (try? await Task.sleep(for: .seconds(untilEnd))) != nil else { return }
        timeUpAlerts += 1
    }

    // MARK: - Wording

    /// "1 round", "8 rounds"
    private static func roundsText(_ count: Int) -> String {
        count == 1 ? "1 round" : "\(count) rounds"
    }

    /// "+1 vs last time", "−2 vs last time", "Same as last time"
    private static func comparison(_ rounds: Int, to previous: Int) -> String {
        let difference = rounds - previous
        if difference == 0 { return "Same as last time" }
        return "\(difference > 0 ? "+" : "−")\(abs(difference)) vs last time"
    }
}

#if DEBUG
private struct SessionAMRAPCardPreviewHost: View {
    /// A short block, so the last minute and "Time's up" come quickly.
    @State private var workoutExercise = WorkoutExercise.amrapBlock(AMRAPEntry(minutes: 2), order: 0)

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                SessionAMRAPCard(
                    item: AMRAPCardItem(time: "2 min", moves: AMRAPCardItem.sample.moves),
                    workoutExercise: $workoutExercise,
                    previousRounds: 7,
                )
                // Start over from any state.
                PillButton(title: "Reset", style: .secondary, size: .compact) {
                    workoutExercise.amrap?.resetRun()
                    workoutExercise.effort = nil
                }
            }
            .padding(16)
        }
        .background(FTColors.background)
    }
}

#Preview("Dark") {
    SessionAMRAPCardPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    SessionAMRAPCardPreviewHost()
        .preferredColorScheme(.light)
}
#endif
