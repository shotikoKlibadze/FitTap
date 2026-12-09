import DesignSystem
import Foundation

/// One exercise's progress, ready to show: the exercise, its latest best
/// set, and the trend against the session before (from
/// `StatsStore.progress`). The set comes split — the number ("21.25") and
/// its unit ("kg /side") — so a tile can set the number large; `value`
/// joins them for a list row. Used by the Stats card and the full
/// progression grid.
struct StatsProgressionItem: Identifiable, Hashable {
    let id: UUID
    let title: String
    /// "21.25", "12", "1:30", "BW + 10".
    let number: String
    /// "kg /side", "reps", "min", "kg".
    let unit: String
    let trend: ProgressionListItem.Trend

    /// "21.25 kg /side" — the number and unit as one line.
    var value: String { "\(number) \(unit)" }

    init(id: UUID = UUID(), title: String, number: String, unit: String, trend: ProgressionListItem.Trend) {
        self.id = id
        self.title = title
        self.number = number
        self.unit = unit
        self.trend = trend
    }
}

extension StatsProgressionItem {
    /// An exercise's progress as a row: its name, the latest best set, and
    /// which way it's going. Shared by the Stats card and the full
    /// progression list.
    init(progress: ExerciseProgress, exercise: Exercise?) {
        let parts = Self.valueParts(progress.latest, exercise: exercise)
        self.init(
            id: progress.exerciseID,
            title: exercise?.name ?? "Exercise",
            number: parts.number,
            unit: parts.unit,
            trend: Self.trend(progress.trend),
        )
    }

    /// "20" "kg /side", "BW + 10" "kg", "1:30" "min" for a hold, or "12"
    /// "reps" when no weight was used.
    private static func valueParts(_ set: LoggedSet, exercise: Exercise?) -> (number: String, unit: String) {
        if exercise?.kind == .hold, let duration = set.duration {
            let parts = HoldTimeFormatter.parts(duration)
            return (parts.value, parts.unit)
        }
        guard let weight = set.weight, weight > 0 else { return ("\(set.reps)", "reps") }
        let unit = WeightUnit.kg.rawValue
        let number = LoadDisplayFormatter.trimmed(weight)
        if exercise?.kind == .bodyweight {
            return ("BW + \(number)", unit)
        }
        switch exercise?.loadMode ?? .total {
        case .perSide: return (number, "\(unit) /side")
        case .perHand: return (number, "\(unit) /hand")
        case .machineStack, .total: return (number, unit)
        }
    }

    private static func trend(_ trend: ProgressTrend) -> ProgressionListItem.Trend {
        switch trend {
        case .up: .up
        case .flat: .flat
        case .down: .down
        }
    }
}

#if DEBUG
extension StatsProgressionItem {
    static let samples: [StatsProgressionItem] = [
        StatsProgressionItem(title: "Bench Press", number: "21.25", unit: "kg /side", trend: .up),
        StatsProgressionItem(title: "Chest Dips", number: "8", unit: "reps", trend: .flat),
        StatsProgressionItem(title: "Lat Pulldown", number: "60", unit: "kg", trend: .up),
        StatsProgressionItem(title: "Cable Row", number: "55", unit: "kg", trend: .flat),
        StatsProgressionItem(title: "Leg Press", number: "120", unit: "kg", trend: .down),
        StatsProgressionItem(title: "Lateral Raise", number: "8", unit: "kg /hand", trend: .flat),
    ]
}
#endif
