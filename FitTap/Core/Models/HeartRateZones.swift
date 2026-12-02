import Foundation

/// The heart-rate zones a run is judged by: which beats per minute count
/// as easy, steady, hard and all out. Five zones in the usual setup, the
/// same ones Apple's Workout app shows, because they are read from Health
/// by the device recording the workout
/// (`LiveWorkoutManager.heartRateZoneBounds`).
///
/// Stored as the heart rates where zones 2, 3, 4… begin. With bounds of
/// 120, 137, 152 and 168: 112 bpm is zone 1, 128 is zone 2, 146 is zone 3,
/// 158 is zone 4 and 178 is zone 5.
struct HeartRateZones: Hashable, Sendable {
    /// Where zones 2, 3, 4… begin, in beats per minute, rising.
    let lowerBounds: [Double]

    /// Nil unless there are at least two bounds (three zones) and they
    /// rise: anything else isn't a set of zones to draw.
    init?(lowerBounds: [Double]) {
        guard lowerBounds.count >= 2, zip(lowerBounds, lowerBounds.dropFirst()).allSatisfy({ $0 < $1 }) else { return nil }
        self.lowerBounds = lowerBounds
    }

    var count: Int {
        lowerBounds.count + 1
    }

    /// The zone a heart rate falls in, counted from 1.
    func zone(for heartRate: Double) -> Int {
        lowerBounds.filter { heartRate >= $0 }.count + 1
    }

    /// Where a heart rate sits on a gauge that gives every zone an equal
    /// stretch: 0 at the start of zone 1, 1 at the end of the last zone.
    ///
    /// Inside a zone the position moves evenly between its two ends, so the
    /// knob creeps toward the next segment as the heart rate climbs. Zone 1
    /// has no lower end and the last zone no upper end, so each borrows the
    /// width of an average zone: with the bounds above (16 bpm apart on
    /// average) the gauge runs from 104 to 184 bpm, and anything beyond
    /// rests on the nearest end.
    func position(of heartRate: Double) -> Double {
        let width = (lowerBounds[lowerBounds.count - 1] - lowerBounds[0]) / Double(lowerBounds.count - 1)
        let zone = zone(for: heartRate)
        let lower = zone == 1 ? lowerBounds[0] - width : lowerBounds[zone - 2]
        let upper = zone == count ? lowerBounds[zone - 2] + width : lowerBounds[zone - 1]
        let within = min(max((heartRate - lower) / (upper - lower), 0), 1)
        return (Double(zone - 1) + within) / Double(count)
    }

    /// Zones worked out from age alone, for when Health has none to give:
    /// the highest heart rate is taken as 220 minus age, and zones 2 to 5
    /// begin at 60, 70, 80 and 90 % of it. Without an age, 30 is assumed.
    /// A rough stand-in: Health's own zones also use the resting heart
    /// rate, and replace these as soon as they arrive.
    static func estimated(age: Int?) -> HeartRateZones {
        let peak = Double(220 - (age ?? 30))
        return HeartRateZones(lowerBounds: [0.6, 0.7, 0.8, 0.9].map { ($0 * peak).rounded() })
            ?? HeartRateZones(lowerBounds: [114, 133, 152, 171])!
    }
}
