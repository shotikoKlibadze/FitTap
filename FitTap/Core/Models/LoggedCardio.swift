import Foundation

/// A cardio effort from a finished cardio session: what stats sum into
/// minutes, and one row on the Cardio screen. Comes from
/// `SwiftDataManager.cardioEntries(from:to:)`.
struct LoggedCardio: Hashable, Sendable {
    /// The workout exercise it was logged as.
    let id: UUID
    let sessionID: UUID
    let exerciseID: UUID
    let duration: TimeInterval
    let distanceMeters: Double?
    /// When its session ended.
    let date: Date
}
