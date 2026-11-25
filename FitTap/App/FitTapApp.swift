import FactoryKit
import SwiftUI

@main
struct FitTapApp: App {
    init() {
        // Started here, not from a screen: the Watch can wake the app in the
        // background, when no screen is ever built.
        Container.shared.watchSyncManager().start()
    }

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
