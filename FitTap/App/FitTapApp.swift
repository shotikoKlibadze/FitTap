import FactoryKit
import SwiftUI

@main
struct FitTapApp: App {
    init() {
        // Started here, not from a screen: the Watch can wake the app in the
        // background, when no screen is ever built.
        Container.shared.watchSyncManager().start()
        // HealthKit wakes the app in the background to hand over a workout
        // the Watch mirrors; the handler must be in place by then.
        Container.shared.liveWorkoutManager().start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
