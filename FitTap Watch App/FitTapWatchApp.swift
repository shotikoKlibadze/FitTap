import SwiftUI

@main
struct FitTapWatchApp: App {
    @WKApplicationDelegateAdaptor private var appDelegate: WatchAppDelegate

    var body: some Scene {
        WindowGroup {
            HomeScreen(store: appDelegate.store, workoutManager: appDelegate.workoutManager)
        }
    }
}
