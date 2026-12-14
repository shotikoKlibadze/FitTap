import Foundation

/// A finished cardio workout's numbers, ready for the run layout: the big
/// headline (distance, or time when nothing measured a distance), time,
/// heart rate and calories, the effort, three speed tiles, and the time
/// and speed in each heart-rate zone. Anything not measured is nil or
/// empty and its place stays hidden.
struct RunDetailsItem: Hashable {
    /// One speed tile: "Avg speed 7.6 km/h", "Pace 7'54" /km".
    struct Speed: Identifiable, Hashable {
        let id: String
        let title: String
        let value: String
        let unit: String
        /// Drawn in the speed colour.
        var isHighlighted = false
    }

    /// One heart-rate zone's row in the table.
    struct Zone: Identifiable, Hashable {
        /// Counted from 1.
        let number: Int
        /// "138–148", "<137", "171+".
        let range: String
        /// Average km/h in the zone, "6.8"; "—" when not recorded.
        let speed: String
        /// "09:09".
        let time: String
        let seconds: TimeInterval

        var id: Int { number }
    }

    /// "7.50", or "90" when there's no distance.
    let headline: String
    /// "km" or "min".
    let headlineUnit: String
    /// "59:15".
    let time: String
    /// "153"; nil without heart rate.
    let averageHeartRate: String?
    /// "182"; nil without a timeline.
    let maxHeartRate: String?
    /// "607"; nil when nothing measured calories.
    let activeEnergy: String?
    /// How it felt, as rated; nil when it wasn't.
    let effort: Effort?
    /// Empty without a distance.
    let speeds: [Speed]
    /// Empty when no zone times were saved.
    let zones: [Zone]
}

#if DEBUG
extension RunDetailsItem {
    static let sample = RunDetailsItem(
        headline: "7.50",
        headlineUnit: "km",
        time: "59:15",
        averageHeartRate: "153",
        maxHeartRate: "182",
        activeEnergy: "607",
        effort: .hard,
        speeds: [
            Speed(id: "average", title: "Avg speed", value: "7.6", unit: "km/h", isHighlighted: true),
            Speed(id: "top", title: "Top speed", value: "9.0", unit: "km/h"),
            Speed(id: "pace", title: "Pace", value: "7'54\"", unit: "/km"),
        ],
        zones: [
            Zone(number: 1, range: "<137", speed: "5.3", time: "13:53", seconds: 833),
            Zone(number: 2, range: "138–148", speed: "6.8", time: "09:09", seconds: 549),
            Zone(number: 3, range: "149–159", speed: "7.8", time: "09:51", seconds: 591),
            Zone(number: 4, range: "160–170", speed: "8.4", time: "09:44", seconds: 584),
            Zone(number: 5, range: "171+", speed: "8.8", time: "16:28", seconds: 988),
        ],
    )

    static let sparring = RunDetailsItem(
        headline: "90",
        headlineUnit: "min",
        time: "1:30:00",
        averageHeartRate: nil,
        maxHeartRate: nil,
        activeEnergy: nil,
        effort: nil,
        speeds: [],
        zones: [],
    )
}
#endif
