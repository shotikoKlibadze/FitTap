import FactoryKit
import Foundation

@MainActor
@Observable
final class SetValuePickerScreenModel {
    let context: SetValuePickerContext
    var selection: Double?
    var isCustom = false
    var customText = ""

    init(context: SetValuePickerContext) {
        self.context = context
        selection = context.currentValue
    }

    var title: String {
        switch context.field {
        case .reps: "Select reps"
        case .weight: context.exerciseKind == .bodyweight ? "Select added weight" : "Select weight"
        case .duration: "Select duration"
        case .distance: "Select distance"
        case .holdTime: "Select time"
        }
    }

    /// "Bench Press — set 1" for reps; for weight, how the number is meant:
    /// "Bench Press — per side"; for cardio, just the exercise.
    var subtitle: String {
        let name = context.exerciseName
        let set = context.setNumber.map { " — set \($0)" } ?? ""
        switch context.field {
        case .reps, .holdTime:
            return name + set
        case .weight:
            switch context.loadMode {
            case .perSide: return "\(name) — per side"
            case .perHand: return "\(name) — per hand"
            case .machineStack: return "\(name) — stack"
            case .total: return "\(name) — total"
            case nil: return name + set
            }
        case .duration, .distance:
            return name
        }
    }

    /// Preset values. Distance: the runs people usually do, in km.
    var values: [Double] {
        switch context.field {
        case .reps: Array(1...15).map(Double.init) + [20, 25, 30]
        case .weight: Array(stride(from: 2.5, through: 50, by: 2.5))
        case .duration: Array(stride(from: 5, through: 90, by: 5))
        case .distance: [1, 2, 3, 4, 5, 6, 7, 8, 10, 12, 15, 21.1]
        case .holdTime: [10, 15, 20, 30, 45, 60, 75, 90, 120, 150, 180, 240]
        }
    }

    var customTitle: String {
        switch context.field {
        case .reps: "Custom Reps"
        case .weight: context.exerciseKind == .bodyweight ? "Custom Added Weight" : "Custom Weight"
        case .duration: "Custom Duration"
        case .distance: "Custom Distance"
        case .holdTime: "Custom Time"
        }
    }

    func edit(with value: Double) -> SetValueEdit {
        SetValueEdit(
            field: context.field,
            workoutExerciseID: context.workoutExerciseID,
            setID: context.setID,
            value: value,
        )
    }
}
