import Foundation

/// A cardio effort: duration required; speed, distance and count optional
/// (count covers jump-rope style logging).
struct CardioEntry: Hashable, Codable, Sendable {
    var duration: TimeInterval
    /// Average speed in km/h.
    var speedKmh: Double?
    var distanceMeters: Double?
    var count: Int?
    /// When the effort started. Nil on templates. With `duration` it bounds the
    /// `HKWorkoutActivity` this entry becomes on HealthKit sync.
    /// See Knowledge/iOSHealthKit/README.md §2.
    var startedAt: Date?
    /// Average heart rate in beats per minute, when a watch recorded it.
    /// Shown one level down on a run; never entered by hand.
    var averageHeartRate: Double?
    /// Seconds spent in each heart-rate zone, zone 1 first, when a watch
    /// measured the run's heart rate. Never entered by hand.
    var zoneSeconds: [TimeInterval]?
    /// Where zones 2, 3, 4… began on that run, in beats per minute: the
    /// ranges `zoneSeconds` were counted against (Health's zones can change
    /// later). See `HeartRateZones`.
    var zoneLowerBounds: [Double]?

    init(
        duration: TimeInterval,
        speedKmh: Double? = nil,
        distanceMeters: Double? = nil,
        count: Int? = nil,
        startedAt: Date? = nil,
        averageHeartRate: Double? = nil,
        zoneSeconds: [TimeInterval]? = nil,
        zoneLowerBounds: [Double]? = nil,
    ) {
        self.duration = duration
        self.speedKmh = speedKmh
        self.distanceMeters = distanceMeters
        self.count = count
        self.startedAt = startedAt
        self.averageHeartRate = averageHeartRate
        self.zoneSeconds = zoneSeconds
        self.zoneLowerBounds = zoneLowerBounds
    }
}
