import HealthKit

extension WorkoutTemplate {
    /// What Health should record this workout as.
    ///
    /// A strength workout is strength training. A cardio workout goes by
    /// its first exercise: "Running" (or anything with run, jog or sprint
    /// in its name, so a custom "Treadmill Run" counts) is a run, a walk is
    /// a walk, and everything else is mixed cardio.
    ///
    /// > Important: The type decides what the Watch measures. Only a run or
    /// > a walk gives distance, and only a run gives speed; a boxing
    /// > session recorded as a run would also land in Health as a run, with
    /// > a made-up distance.
    ///
    /// - Parameter catalog: Every exercise by id, to read the name.
    func healthActivity(catalog: [UUID: Exercise]) -> HKWorkoutActivityType {
        guard type == .cardio else { return .traditionalStrengthTraining }
        let first = exercises.min { $0.order < $1.order }
        guard let name = first.flatMap({ catalog[$0.exerciseID]?.name.lowercased() }) else { return .mixedCardio }
        if ["run", "jog", "sprint"].contains(where: name.contains) { return .running }
        if name.contains("walk") { return .walking }
        return .mixedCardio
    }
}
