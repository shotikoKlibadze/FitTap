import Foundation

/// One heart-rate zone in `HeartRateZoneList`: its number, the beats per
/// minute it covers, and how long the run has spent in it. The zone the
/// heart rate is in now also carries when the current stay began, and the
/// list adds the time since then as it ticks.
public struct HeartRateZoneRow: Identifiable, Hashable, Sendable {
    /// Counted from 1; also picks the zone's colour.
    public let zone: Int
    /// The beats per minute the zone covers, formatted: "<137", "138–148",
    /// "171+".
    public let range: String
    /// Seconds spent in the zone before the current stay.
    public let time: TimeInterval
    /// When the current stay in this zone began; nil unless the heart rate
    /// is in it now.
    public let runningSince: Date?

    public init(zone: Int, range: String, time: TimeInterval, runningSince: Date? = nil) {
        self.zone = zone
        self.range = range
        self.time = time
        self.runningSince = runningSince
    }

    public var id: Int { zone }

    /// The whole time in the zone as of `now`.
    public func time(at now: Date) -> TimeInterval {
        time + (runningSince.map { max(now.timeIntervalSince($0), 0) } ?? 0)
    }
}
