import Foundation

/// Everything that travels between the iPhone and the Watch while a live
/// workout runs, sent as JSON over the mirrored HealthKit workout session
/// (`sendToRemoteWorkoutSession(data:)`). Each device applies what it
/// receives; when both change the same set, the last message to arrive
/// wins. Shared by both targets.
nonisolated enum LiveWorkoutMessage: Codable, Sendable {
    /// Watch → iPhone: the Watch started this planned session. Sent when
    /// recording begins, and again whenever the phone asks.
    case start(sessionID: UUID)
    /// iPhone → Watch: "which workout is this?" The phone sends it as soon
    /// as it takes over a mirrored session it knows nothing about. The
    /// Watch's first `start` can arrive before the phone app, woken in the
    /// background, is listening, and is then lost; this asks again.
    case whichWorkout
    /// Watch → iPhone: "send me the workout." The phone started it and
    /// launched the Watch, but its snapshot can go out before the link is
    /// ready and be lost, so the Watch keeps asking until one arrives.
    case sendWorkout
    /// iPhone → Watch: the whole workout. Sent when the link comes up and
    /// whenever exercises are added, removed or reordered.
    case snapshot(LiveWorkoutSnapshot)
    /// Both ways: a set became open, done or failed.
    case setChanged(setID: UUID, state: WatchSessionResult.SetState)
    /// Both ways: an exercise was rated, or its rating cleared.
    case effort(exerciseID: UUID, effort: String?)
    /// Watch → iPhone, every few seconds: the latest of everything the
    /// Watch measures. Beats per minute now, active kilocalories so far,
    /// metres covered so far and metres per second now (the last two only
    /// on a run or a walk), and where heart-rate zones 2, 3, 4… begin, in
    /// beats per minute. A reading the Watch doesn't have is nil.
    case stats(heartRate: Double?, activeEnergy: Double?, distance: Double?, speed: Double?, zoneBounds: [Double]?)
    /// Both ways: the workout is done.
    case finish(endedAt: Date)
    /// Watch → iPhone: the workout was saved to Health under this id.
    case saved(healthKitWorkoutID: UUID)
    /// Both ways: the workout was thrown away.
    case cancel

    /// The message's name without its contents, for the console.
    var name: String {
        switch self {
        case .start: "start"
        case .whichWorkout: "whichWorkout"
        case .sendWorkout: "sendWorkout"
        case .snapshot: "snapshot"
        case .setChanged: "setChanged"
        case .effort: "effort"
        case .stats: "stats"
        case .finish: "finish"
        case .saved: "saved"
        case .cancel: "cancel"
        }
    }

    var data: Data? {
        try? JSONEncoder().encode(self)
    }

    init?(data: Data) {
        guard let message = try? JSONDecoder().decode(Self.self, from: data) else { return nil }
        self = message
    }
}
