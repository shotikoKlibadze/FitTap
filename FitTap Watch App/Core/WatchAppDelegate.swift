import HealthKit
import WatchKit

/// Owns the app's long-lived objects, so the system can reach them too:
/// when the iPhone starts a workout, it launches this app and hands the
/// workout's configuration to `handle(_:)`, possibly before any screen
/// exists.
final class WatchAppDelegate: NSObject, WKApplicationDelegate {
    /// What the iPhone last sent, kept for the app's whole life.
    let store = WatchStore()
    private(set) lazy var workoutManager = WatchWorkoutManager(store: store)

    /// The iPhone launched this app to record a workout it started.
    func handle(_ workoutConfiguration: HKWorkoutConfiguration) {
        workoutManager.startFromPhone(workoutConfiguration)
    }
}
