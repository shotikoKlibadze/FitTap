import Foundation

/// An exercise's best set ever, ready for `PersonalBestCard`: the number
/// set large ("21.25", "BW + 5", "1:30"), the rest of the set beside it
/// ("kg × 8", "× 12", "min"), how the weight is meant ("per side", "per
/// hand", or nothing), and the day it was set ("Dec 3").
struct PersonalBestItem: Hashable {
    let number: String
    let detail: String
    let qualifier: String?
    let date: String
}

#if DEBUG
extension PersonalBestItem {
    static let sample = PersonalBestItem(number: "21.25", detail: "kg × 8", qualifier: "per side", date: "Dec 3")
}
#endif
