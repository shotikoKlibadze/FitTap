import Foundation

/// What Health recorded for one finished workout: what the summary card
/// shows. Read from Health each time through `HealthKitManager`, never
/// stored in FitTap's database. A number Health doesn't have (no heart-rate
/// sensor, no permission) is nil, and the card leaves it out.
struct WorkoutHealthSummary: Hashable, Sendable {
    /// One heart-rate reading, for the curve.
    struct HeartRatePoint: Hashable, Sendable {
        let date: Date
        /// Beats per minute.
        let beatsPerMinute: Double
    }

    let duration: TimeInterval
    /// Beats per minute.
    let averageHeartRate: Double?
    /// Beats per minute.
    let peakHeartRate: Double?
    /// Kilocalories burned by moving, on top of resting energy.
    let activeEnergy: Double?
    /// In time order; empty without heart-rate readings.
    let heartRate: [HeartRatePoint]
    /// Recorded by an Apple Watch, rather than the iPhone.
    let isFromWatch: Bool
}
