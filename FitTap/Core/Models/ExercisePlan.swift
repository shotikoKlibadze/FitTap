import Foundation

/// How a workout plans one exercise when every set is the same: the weight
/// and reps the user will be asked for next time. Comes from
/// `WorkoutStore.plans(ofExercise:)`.
struct ExercisePlan: Hashable, Sendable {
    /// The workout it's planned in.
    let workoutName: String
    /// As entered (per side, per hand…), in kg.
    let weight: Double
    let reps: Int
}
