import FactoryKit
import Foundation

@MainActor
@Observable
final class AddExerciseScreenModel {
    @ObservationIgnored
    @Injected(\.exerciseStore) private var exerciseStore

    var filter: AddExerciseFilter
    /// The picks, in the order they were tapped — the order of an AMRAP's
    /// round.
    private(set) var pickOrder: [UUID] = []
    /// Shows the New Exercise sheet.
    var isCreatingExercise = false
    /// The exercise swiped to delete. It stays set after the alert closes,
    /// since the alert's confirm runs only once it is fully gone.
    private(set) var pendingDeleteID: UUID?
    /// Shows the delete confirmation.
    var isConfirmingDelete = false

    private let amrap: AddExerciseAMRAP
    /// How the picks go into the workout: as separate exercises, or as the
    /// moves of one AMRAP block.
    private(set) var mode: AddExerciseMode

    init(filter: AddExerciseFilter = .all, amrap: AddExerciseAMRAP = .hidden) {
        self.filter = filter
        self.amrap = amrap
        if case .addingMoves = amrap {
            mode = .amrap
        } else {
            mode = .normal
        }
    }

    private var isAMRAPOn: Bool {
        mode == .amrap
    }

    var exercises: [Exercise] {
        exerciseStore.pickable
            .sorted { $0.name < $1.name }
            .filter(filter.includes)
            .filter { !isAMRAPOn || $0.fitsAMRAP }
    }

    var selectedExerciseIDs: Set<UUID> {
        Set(pickOrder)
    }

    func toggleExercise(_ id: UUID) {
        if let index = pickOrder.firstIndex(of: id) {
            pickOrder.remove(at: index)
        } else {
            pickOrder.append(id)
        }
    }

    /// The picked exercises in catalog order — the order they're added in
    /// as separate exercises.
    var pickedExerciseIDs: [UUID] {
        let picked = selectedExerciseIDs
        return exerciseStore.pickable
            .sorted { $0.name < $1.name }
            .map(\.id)
            .filter(picked.contains)
    }

    // MARK: - Mode

    /// The mode picker is offered only where a mode can be chosen: not in a
    /// cardio workout or a workout being done, and not when the screen was
    /// opened from an AMRAP card, where the mode is fixed.
    var showsModePicker: Bool {
        amrap == .offered
    }

    /// Cardio can't be a move, so its chip steps aside while the mode is on.
    var showsCardioChip: Bool {
        !isAMRAPOn
    }

    /// Each pick's place in the round, 1-based; empty outside AMRAP mode,
    /// where order means nothing.
    var pickNumbers: [UUID: Int] {
        guard isAMRAPOn else { return [:] }
        return Dictionary(uniqueKeysWithValues: pickOrder.enumerated().map { ($1, $0 + 1) })
    }

    /// Switches the mode. A mode that isn't built yet is ignored. Going to
    /// AMRAP drops picks that can't be a move (cardio, holds) and leaves the
    /// cardio list.
    func selectMode(_ newMode: AddExerciseMode) {
        guard amrap == .offered, newMode.isAvailable, newMode != mode else { return }
        mode = newMode
        guard isAMRAPOn else { return }
        let allowed = Set(exerciseStore.pickable.filter(\.fitsAMRAP).map(\.id))
        pickOrder.removeAll { !allowed.contains($0) }
        if filter == .cardio { filter = .all }
    }

    /// What goes back to the workout in AMRAP mode: the moves in tap order,
    /// for a new block or the one this screen was opened from.
    var amrapPick: AMRAPPick? {
        guard isAMRAPOn, !pickOrder.isEmpty else { return nil }
        guard case .addingMoves(let blockID) = amrap else {
            return AMRAPPick(exerciseIDs: pickOrder, blockID: nil)
        }
        return AMRAPPick(exerciseIDs: pickOrder, blockID: blockID)
    }

    // MARK: - Titles

    var toolbarTitle: String {
        if case .addingMoves = amrap { return "Add Moves" }
        return "Add Exercise"
    }

    var listTitle: String {
        isAMRAPOn ? "Pick the moves in order" : "\(exercises.count) Exercises"
    }

    /// The bottom button: what a tap will add.
    var addTitle: String {
        let count = pickOrder.count
        if case .addingMoves = amrap {
            switch count {
            case 0: return "Add Moves"
            case 1: return "Add 1 Move"
            default: return "Add \(count) Moves"
            }
        }
        if isAMRAPOn {
            return count == 0 ? "Create AMRAP" : "Create AMRAP · \(count)"
        }
        switch count {
        case 0: return "Add Exercises"
        case 1: return "Add 1 Exercise · 1 set"
        default: return "Add \(count) Exercises · 1 set each"
        }
    }

    var discardMessage: String {
        let count = pickOrder.count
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
        pickOrder.removeAll { $0 == id }
        pendingDeleteID = nil
    }

    func didTapCreateExercise() {
        isCreatingExercise = true
    }

    /// Saves the new exercise, picks it, and closes the sheet — the Add
    /// button then takes it into the workout with the rest of the picks.
    func createExercise(_ exercise: Exercise) {
        exerciseStore.add(exercise)
        // A new cardio or hold exercise can't be a move, so it isn't picked.
        if !isAMRAPOn || exercise.fitsAMRAP {
            pickOrder.append(exercise.id)
        }
        isCreatingExercise = false
    }
}
