import FactoryKit
import Foundation

/// Every exercise the app knows: the built-in catalog plus the ones the user
/// creates, saved in the database. One instance for the app (see
/// `Container.exerciseStore`), so an exercise created while picking is there
/// when the workout looks it up.
@MainActor
@Observable
final class ExerciseStore {
    @ObservationIgnored @Injected(\.swiftDataManager) private var database

    /// Every exercise, deleted ones too: logged workouts still look them up.
    private(set) var exercises: [Exercise] = []
    /// The ones the user deleted from the list.
    private(set) var deletedIDs: Set<UUID> = []

    init() {
        exercises = database.exercises()
        deletedIDs = database.hiddenExerciseIDs()
    }

    /// The exercises to pick from: every one the user hasn't deleted.
    var pickable: [Exercise] {
        exercises.filter { !deletedIDs.contains($0.id) }
    }

    func exercise(id: UUID) -> Exercise? {
        exercises.first { $0.id == id }
    }

    /// Saves a new exercise and adds it to the list.
    func add(_ exercise: Exercise) {
        database.save(exercise)
        exercises.append(exercise)
    }

    /// Deletes the exercise from the list to pick from. History keeps it:
    /// workouts already logged with it still show it.
    func delete(id: UUID) {
        database.hideExercise(id: id)
        deletedIDs.insert(id)
    }
}
