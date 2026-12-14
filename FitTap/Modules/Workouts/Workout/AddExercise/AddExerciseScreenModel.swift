import FactoryKit
import Foundation

@MainActor
@Observable
final class AddExerciseScreenModel {
    @ObservationIgnored
    @Injected(\.exerciseStore) private var exerciseStore

    var filter: AddExerciseFilter
    private(set) var selectedExerciseIDs: Set<UUID> = []
    /// Shows the New Exercise sheet.
    var isCreatingExercise = false
    /// The exercise swiped to delete. It stays set after the alert closes,
    /// since the alert's confirm runs only once it is fully gone.
    private(set) var pendingDeleteID: UUID?
    /// Shows the delete confirmation.
    var isConfirmingDelete = false

    init(filter: AddExerciseFilter = .all) {
        self.filter = filter
    }

    var exercises: [Exercise] {
        exerciseStore.pickable
            .sorted { $0.name < $1.name }
            .filter(filter.includes)
    }

    func toggleExercise(_ id: UUID) {
        if selectedExerciseIDs.contains(id) {
            selectedExerciseIDs.remove(id)
        } else {
            selectedExerciseIDs.insert(id)
        }
    }

    /// The picked exercises in catalog order — the order they're added in.
    var pickedExerciseIDs: [UUID] {
        exerciseStore.pickable
            .sorted { $0.name < $1.name }
            .map(\.id)
            .filter(selectedExerciseIDs.contains)
    }

    var discardMessage: String {
        let count = selectedExerciseIDs.count
        return count == 1
            ? "The exercise you picked won't be added."
            : "The \(count) exercises you picked won't be added."
    }

    /// "Delete Bench Press?"
    var deleteTitle: String {
        let name = pendingDeleteID.flatMap(exerciseStore.exercise(id:))?.name ?? "exercise"
        return "Delete \(name)?"
    }

    var deleteMessage: String {
        "It won't show up here again. Workouts you've already logged keep it."
    }

    /// A row swiped and Delete tapped: asks first.
    func didSwipeDelete(id: UUID) {
        pendingDeleteID = id
        isConfirmingDelete = true
    }

    /// Deletes the exercise the user confirmed, and unpicks it.
    func confirmDelete() {
        guard let id = pendingDeleteID else { return }
        exerciseStore.delete(id: id)
        selectedExerciseIDs.remove(id)
        pendingDeleteID = nil
    }

    func didTapCreateExercise() {
        isCreatingExercise = true
    }

    /// Saves the new exercise, picks it, and closes the sheet — the Add
    /// button then takes it into the workout with the rest of the picks.
    func createExercise(_ exercise: Exercise) {
        exerciseStore.add(exercise)
        selectedExerciseIDs.insert(exercise.id)
        isCreatingExercise = false
    }
}
