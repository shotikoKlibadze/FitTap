import FactoryKit
import Foundation

@MainActor
@Observable
final class RootViewModel {
    var selectedTab: AppTab = .home
    /// First launch: onboarding shows instead of the tabs until it's
    /// finished or skipped. Remembered, so it shows once.
    private(set) var showsOnboarding = !UserDefaults.standard.bool(forKey: RootViewModel.onboardingDoneKey)

    private static let onboardingDoneKey = "onboardingDone"

    func finishOnboarding() {
        UserDefaults.standard.set(true, forKey: Self.onboardingDoneKey)
        showsOnboarding = false
    }
}
