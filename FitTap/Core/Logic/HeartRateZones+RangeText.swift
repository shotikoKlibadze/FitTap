import Foundation

extension HeartRateZones {
    /// The whole beats per minute a zone covers, counted from 1: "<137" for
    /// the first, "138–148" in between, "171+" for the last.
    func rangeText(ofZone number: Int) -> String {
        let starts = lowerBounds.map { Int($0.rounded()) }
        if number == 1 { return "<\(starts[0])" }
        if number == count { return "\(starts[number - 2])+" }
        return "\(starts[number - 2])–\(starts[number - 1] - 1)"
    }
}
