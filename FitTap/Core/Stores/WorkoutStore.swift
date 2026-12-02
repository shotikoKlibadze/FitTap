import FactoryKit
import Foundation

/// Every workout the user can start or plan, saved in the database, in the
/// order they were made. One instance for the app (see
/// `Container.workoutStore`).
@MainActor
@Observable
final class WorkoutStore {
    @ObservationIgnored @Injected(\.swiftDataManager) private var database
    @ObservationIgnored @Injected(\.workoutSessionStore) private var sessionStore

    private(set) var templates: [WorkoutTemplate] = []
    /// Goes up whenever a workout or a planned day's copy changes; screens
    /// that show what's planned reload on it.
    private(set) var revision = 0

    init() {
        templates = database.templates()
    }

    func template(id: UUID) -> WorkoutTemplate? {
        templates.first { $0.id == id }
    }

    /// Saves a new workout and adds it to the end of the list.
    func add(_ template: WorkoutTemplate) {
        database.save(template)
        templates.append(template)
        revision += 1
    }

    /// Saves the workout with the same id; unknown ids are ignored. Planned
    /// sessions following it pick up the change.
    func update(_ template: WorkoutTemplate) {
        guard let index = templates.firstIndex(where: { $0.id == template.id }) else { return }
        database.save(template)
        templates[index] = template
        sessionStore.reload()
        revision += 1
    }

    /// How the exercise is planned next: in every workout that has it, and
    /// on every planned day that keeps its own copy. Only plans where every
    /// set has the same weight and reps count; mixed sets and sets without
    /// a weight are left out.
    func plans(ofExercise exerciseID: UUID) -> [ExercisePlan] {
        let ownCopies = sessionStore.sessions
            .filter { $0.status == .planned && $0.startedAt == nil && !$0.followsWorkout }
            .map(\.workout)
        return (templates + ownCopies).flatMap { workout in
            workout.exercises
                .filter { $0.exerciseID == exerciseID }
                .compactMap { entry -> ExercisePlan? in
                    guard
                        let first = entry.sets.first,
                        let weight = first.weight,
                        entry.sets.allSatisfy({ $0.weight == weight && $0.reps == first.reps })
                    else { return nil }
                    return ExercisePlan(workoutName: workout.name, weight: weight, reps: first.reps)
                }
        }
    }

    /// Plans every set of the exercise at this weight and these reps, in
    /// every workout that has it and every planned day that keeps its own
    /// copy. Days following a workout pick the change up from it. Logged,
    /// started and missed sessions stay as they were.
    ///
    /// - Returns: The names of the workouts changed, in list order, each
    ///   once; empty when nothing has the exercise.
    @discardableResult
    func plan(exercise exerciseID: UUID, weight: Double, reps: Int) -> [String] {
        var names: [String] = []
        for template in templates {
            guard let changed = template.planning(exercise: exerciseID, weight: weight, reps: reps) else { continue }
            update(changed)
            names.append(changed.name)
        }
        let ownCopies = sessionStore.sessions.filter { session in
            session.status == .planned && session.startedAt == nil && !session.followsWorkout
        }
        for session in ownCopies {
            guard let workout = session.workout.planning(exercise: exerciseID, weight: weight, reps: reps) else { continue }
            var changed = session
            changed.workout = workout
            sessionStore.update(changed)
            if !names.contains(workout.name) {
                names.append(workout.name)
            }
        }
        revision += 1
        return names
    }

    /// Deletes the workout. Its planned days keep a copy and stay on the
    /// calendar; logged sessions are untouched.
    func remove(id: UUID) {
        database.deleteTemplate(id: id)
        templates.removeAll { $0.id == id }
        sessionStore.reload()
        revision += 1
    }
}
