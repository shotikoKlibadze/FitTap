import Foundation

/// One moment of a recorded run: how far in it was, and what the Watch
/// measured then. A run keeps one about every ten seconds
/// (`CardioEntry.timeline`), enough to draw its heart rate and speed over
/// time, or to split it by kilometre.
struct CardioSample: Hashable, Codable, Sendable {
    /// Seconds since the run started.
    let offset: TimeInterval
    /// Beats per minute; nil when nothing measured it then.
    let heartRate: Double?
    /// Metres per second; nil when nothing measured it then.
    let speed: Double?
    /// Metres covered so far; nil without a distance reading.
    let distance: Double?
}
