import HealthKit

extension HKWorkoutZoneConfiguration {
    /// Where zones 2, 3, 4… begin, in beats per minute, lowest first.
    ///
    /// Health describes five heart-rate zones as five ranges; four numbers
    /// say the same thing, because the zones touch: with zone 2 starting at
    /// 120 and zone 3 at 137, zone 2 is 120 to 137. Zone 1 has no lower
    /// end and the last zone no upper end, so neither adds a number. This
    /// short list is what travels from the Watch to the iPhone
    /// (`LiveWorkoutMessage.stats`). Shared by both targets.
    nonisolated var lowerBounds: [Double] {
        let beatsPerMinute = HKUnit.count().unitDivided(by: .minute())
        return zones.compactMap { $0.minimum?.doubleValue(for: beatsPerMinute) }
    }
}
