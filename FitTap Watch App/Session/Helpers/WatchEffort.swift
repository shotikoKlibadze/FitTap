import SwiftUI

/// How an exercise felt, picked once every set is done: the iPhone's
/// `Effort` for the Watch, with the same names and colours. Its raw value is
/// what travels back to the phone.
enum WatchEffort: String, CaseIterable, Identifiable {
    case easy
    case medium
    case hard

    var id: Self { self }

    var title: String {
        switch self {
        case .easy: "Easy"
        case .medium: "Medium"
        case .hard: "Hard"
        }
    }

    var color: Color {
        switch self {
        case .easy: WatchColors.greenAccent
        case .medium: WatchColors.yellow
        case .hard: WatchColors.redAccent
        }
    }
}
