import Foundation

/// The Watch asking the phone to take a planned workout off its day. The
/// phone owns the data, so the Watch only asks; the next `WatchWeek` then
/// comes without that session. Shared by both targets. It travels as JSON in
/// a WatchConnectivity user-info transfer under `userInfoKey`, queued behind
/// any earlier request, so adding a workout and then removing it reach the
/// phone in that order.
nonisolated struct WatchRemoveRequest: Codable, Sendable, Hashable {
    /// The session to remove.
    let sessionID: UUID

    static let userInfoKey = "remove"
}
