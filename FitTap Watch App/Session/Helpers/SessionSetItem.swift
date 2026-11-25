import Foundation

/// One set while working out: its words, and whether it's been checked.
struct SessionSetItem: Identifiable, Hashable {
    let id: UUID
    /// 1, 2, 3…
    let number: Int
    /// "10 × 20".
    let title: String
    var status: WatchCompletionButton.Status
}
