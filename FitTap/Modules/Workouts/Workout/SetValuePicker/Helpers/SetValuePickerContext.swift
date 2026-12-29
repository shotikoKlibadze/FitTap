import Foundation

/// Everything the set value picker needs to know: which value of which
/// exercise it edits, and the value it starts on. Reps and weight belong to
/// a set; duration and distance belong to a cardio exercise as a whole.
struct SetValuePickerContext: Hashable, Sendable {
    enum Field: Hashable, Sendable {
        case reps
        case weight
        /// Cardio duration, in minutes.
        case duration
        /// A run's distance, in kilometres.
        case distance
        /// A hold set's time, in seconds.
        case holdTime
    }

    let field: Field
    let workoutExerciseID: UUID
    /// The set being edited — or, in an AMRAP block, the move. Nil for
    /// cardio fields and an AMRAP's time.
    let setID: UUID?
    let exerciseName: String
    /// 1-based, as shown on the card; nil for cardio fields and AMRAPs.
    let setNumber: Int?
    let exerciseKind: ExerciseKind
    let loadMode: LoadMode?
    let currentValue: Double?
}

extension SetValuePickerContext {
    /// Reps or weight of one set, starting on its current value; nil when the
    /// set is gone. A hold set has one value, its time: the card reports it
    /// as reps, and it opens as `.holdTime` here.
    static func set(_ field: Field, of workoutExercise: WorkoutExercise, setID: UUID, exercise: Exercise) -> Self? {
        guard let setIndex = workoutExercise.sets.firstIndex(where: { $0.id == setID }) else { return nil }
        let set = workoutExercise.sets[setIndex]
        let field = exercise.kind == .hold ? .holdTime : field
        let currentValue: Double? = switch field {
        case .reps: Double(set.reps)
        case .holdTime: set.duration
        case .weight, .duration, .distance: set.weight
        }
        return SetValuePickerContext(
            field: field,
            workoutExerciseID: workoutExercise.id,
            setID: setID,
            exerciseName: exercise.name,
            setNumber: setIndex + 1,
            exerciseKind: exercise.kind,
            loadMode: exercise.loadMode,
            currentValue: currentValue,
        )
    }

    /// Duration or distance of a cardio exercise; nil when it isn't cardio.
    static func cardio(_ field: Field, of workoutExercise: WorkoutExercise, exercise: Exercise) -> Self? {
        guard let cardio = workoutExercise.cardio else { return nil }
        return SetValuePickerContext(
            field: field,
            workoutExerciseID: workoutExercise.id,
            setID: nil,
            exerciseName: exercise.name,
            setNumber: nil,
            exerciseKind: exercise.kind,
            loadMode: nil,
            currentValue: field == .duration ? cardio.duration / 60 : cardio.distanceMeters.map { $0 / 1000 },
        )
    }

    /// Reps or weight of one move in an AMRAP block, starting on its current
    /// value; nil when the block or the move is gone.
    static func amrapMove(_ field: Field, of block: WorkoutExercise, moveID: UUID, catalog: [UUID: Exercise]) -> Self? {
        guard
            let move = block.amrap?.moves.first(where: { $0.id == moveID }),
            let exercise = catalog[move.exerciseID]
        else { return nil }
        return SetValuePickerContext(
            field: field,
            workoutExerciseID: block.id,
            setID: moveID,
            exerciseName: exercise.name,
            setNumber: nil,
            exerciseKind: exercise.kind,
            loadMode: exercise.loadMode,
            currentValue: field == .reps ? Double(move.reps) : move.weight,
        )
    }

    /// How long an AMRAP block runs, in minutes; nil when it isn't one.
    static func amrapMinutes(of block: WorkoutExercise) -> Self? {
        guard let amrap = block.amrap else { return nil }
        return SetValuePickerContext(
            field: .duration,
            workoutExerciseID: block.id,
            setID: nil,
            exerciseName: "AMRAP",
            setNumber: nil,
            exerciseKind: .bodyweight,
            loadMode: nil,
            currentValue: Double(amrap.minutes),
        )
    }
}
