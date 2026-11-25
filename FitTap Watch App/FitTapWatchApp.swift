import SwiftUI

@main
struct FitTapWatchApp: App {
    /// What the iPhone last sent, kept for the app's whole life.
    @State private var store = WatchStore()

    var body: some Scene {
        WindowGroup {
            HomeScreen(store: store)
        }
    }
}
