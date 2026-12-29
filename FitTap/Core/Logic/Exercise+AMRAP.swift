import Foundation

extension Exercise {
    /// Whether the exercise can be a move in an AMRAP: anything counted in
    /// reps. Cardio and holds are measured in time, so they can't.
    var fitsAMRAP: Bool {
        switch kind {
        case .weightlifting, .bodyweight: true
        case .cardio, .hold: false
        }
    }
}
