import Foundation

/// A cardio effort: duration required; distance and count optional. Only
/// running logs a distance (`Exercise.tracksDistance`); sparring is time
/// alone.
struct CardioEntry: Hashable, Codable, Sendable {
    var duration: TimeInterval
    var distanceMeters: Double?
    var count: Int?
    /// When the effort started. Nil on templates. With `duration` it bounds the
    /// `HKWorkoutActivity` this entry becomes on HealthKit sync.
    /// See Knowledge/iOSHealthKit/README.md §2.
    var startedAt: Date?
    /// Average heart rate in beats per minute, when a watch recorded it.
    /// Shown one level down on a run; never entered by hand.
    var averageHeartRate: Double?
    /// Active kilocalories, when a watch measured them. Never entered by hand.
    var activeEnergy: Double?
    /// Seconds spent in each heart-rate zone, zone 1 first, when a watch
    /// measured the run's heart rate. Never entered by hand.
    var zoneSeconds: [TimeInterval]?
    /// Where zones 2, 3, 4… began on that run, in beats per minute: the
    /// ranges `zoneSeconds` were counted against (Health's zones can change
    /// later). See `HeartRateZones`.
    var zoneLowerBounds: [Double]?
    /// Metres covered in each heart-rate zone, zone 1 first, alongside
    /// `zoneSeconds`: together they give the speed in each zone
    /// (`averageSpeed(inZone:)`). Never entered by hand.
    var zoneMeters: [Double]?
    /// The run's heart rate, speed and distance about every ten seconds, as
    /// the Watch measured them. Never entered by hand.
    var timeline: [CardioSample]?

    init(
        duration: TimeInterval,
        distanceMeters: Double? = nil,
        count: Int? = nil,
        startedAt: Date? = nil,
        averageHeartRate: Double? = nil,
        activeEnergy: Double? = nil,
        zoneSeconds: [TimeInterval]? = nil,
        zoneLowerBounds: [Double]? = nil,
        zoneMeters: [Double]? = nil,
        timeline: [CardioSample]? = nil,
    ) {
        self.duration = duration
        self.distanceMeters = distanceMeters
        self.count = count
        self.startedAt = startedAt
        self.averageHeartRate = averageHeartRate
        self.activeEnergy = activeEnergy
        self.zoneSeconds = zoneSeconds
        self.zoneLowerBounds = zoneLowerBounds
        self.zoneMeters = zoneMeters
        self.timeline = timeline
    }

    /// Average speed in metres per second while the heart rate was in
    /// `zone` (counted from 1); nil when the run has no such zone or spent
    /// no time or distance in it.
    func averageSpeed(inZone zone: Int) -> Double? {
        guard let zoneSeconds, let zoneMeters,
              zoneSeconds.indices.contains(zone - 1), zoneMeters.indices.contains(zone - 1)
        else { return nil }
        let seconds = zoneSeconds[zone - 1]
        let meters = zoneMeters[zone - 1]
        guard seconds > 0, meters > 0 else { return nil }
        return meters / seconds
    }
}
