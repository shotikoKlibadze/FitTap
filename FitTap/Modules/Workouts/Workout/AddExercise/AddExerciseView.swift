import DesignSystem
import SwiftUI

struct AddExerciseView: View {
    @Binding var filter: AddExerciseFilter
    /// "56 Exercises", or what to do in AMRAP mode.
    let listTitle: String
    let exercises: [Exercise]
    let selectedIDs: Set<UUID>
    /// Each pick's place in an AMRAP round; empty outside AMRAP mode.
    var pickNumbers: [UUID: Int] = [:]
    /// The mode picker pinned ahead of the chips.
    var showsModePicker = false
    /// How the picks go into the workout.
    @Binding var mode: AddExerciseMode
    var showsCardioChip = true
    /// The bottom button's title: what a tap will add.
    let addTitle: String
    let onToggleExercise: (UUID) -> Void
    /// Swiped left and tapped Delete on a row.
    let onDeleteExercise: (UUID) -> Void
    let onTapAdd: () -> Void

    /// Width of the mode picker's chip, pinned ahead of the filter chips.
    @State private var pickerWidth: CGFloat = 0

    /// Where the filter chips start: past the gutter, and past the pinned
    /// picker and a chip gap when it's shown.
    private var chipsLeading: CGFloat {
        showsModePicker ? 16 + pickerWidth + 8 : 16
    }

    /// The open picker: its header, three rows and the list's padding.
    private static let modePickerHeight: CGFloat = 41 + 3 * 36 + 8

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                SectionHeader(title: listTitle)
                    .contentTransition(.opacity)

                VStack(spacing: 0) {
                    ForEach(Array(exercises.enumerated()), id: \.element.id) { index, exercise in
                        ExerciseListItem(
                            exercise: exercise,
                            isSelected: selectedIDs.contains(exercise.id),
                            number: pickNumbers[exercise.id],
                            position: position(index),
                        ) {
                            onToggleExercise(exercise.id)
                        }
                        // Swipe left to delete the exercise.
                        .swipeActions(edge: .trailing) {
                            Button(role: .destructive) {
                                onDeleteExercise(exercise.id)
                            } label: {
                                Label { Text("Delete") } icon: { FTIcons.trash }
                                    // Just the icon, centred; "Delete" stays for VoiceOver.
                                    .labelStyle(.iconOnly)
                            }
                        }
                    }
                }
            }
        }
        .contentMargins(.horizontal, 16, for: .scrollContent)
        .scrollIndicators(.hidden)
        // Swipe actions on the rows: one open at a time, closed by scrolling
        // or a tap elsewhere.
        .swipeActionsContainer()
        // The filter bar floats: the list scrolls under it and fades out
        // through the gradient behind it.
        .safeAreaInset(edge: .top, spacing: 16) {
            filterBar
                .background {
                    // Solid from the screen top to the chips' top edge, then a
                    // fade across the whole 40pt row and 16pt past it, so rows
                    // dissolve as they pass under.
                    VStack(spacing: 0) {
                        FTColors.background
                        FTGradients.fadeTop
                            .frame(height: 40 + 16) // the full chip row + overhang
                    }
                    .padding(.bottom, -16)
                    .ignoresSafeArea(edges: .top)
                    .allowsHitTesting(false)
                }
        }
        .bottomActionBar {
            GlassPillButton(title: addTitle, disabled: selectedIDs.isEmpty, action: onTapAdd)
        }
        .background(FTColors.background)
    }

    /// The mode picker stays put; the filter chips scroll away under it.
    private var filterBar: some View {
        ZStack(alignment: .leading) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    Chip(title: "All", isSelected: filter == .all) {
                        filter = .all
                    }
                    // Right after All, so a cardio workout opening on it shows it.
                    if showsCardioChip {
                        Chip(title: "Cardio", isSelected: filter == .cardio) {
                            filter = .cardio
                        }
                        .transition(.opacity)
                    }
                    ForEach(MuscleGroup.exerciseGroups, id: \.self) { group in
                        Chip(title: group.displayName, isSelected: filter == .muscle(group)) {
                            filter = .muscle(group)
                        }
                    }
                }
            }
            .contentMargins(.leading, chipsLeading, for: .scrollContent)
            .contentMargins(.trailing, 16, for: .scrollContent)
            // Chips are cut off just before the pinned picker instead of
            // being hidden by a solid block, so the bar's one fade shows
            // behind the picker exactly as it does behind the chips.
            .mask {
                Rectangle()
                    .padding(.leading, showsModePicker ? chipsLeading - 4 : 0)
            }

            if showsModePicker {
                // Grows in place into the list of modes, like the muscle
                // pickers on New Exercise. Picking the chosen mode again
                // clears it, which here means back to Default.
                ChipPicker(
                    placeholder: "Add as",
                    options: AddExerciseMode.allCases,
                    selection: Binding(get: { mode }, set: { mode = $0 ?? .normal }),
                    title: \.title,
                    style: .chip,
                    icon: { $0 == .amrap ? FTIcons.timer : nil },
                    isAccented: \.groupsPicks,
                    openHeight: Self.modePickerHeight,
                )
                .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { pickerWidth = $0 }
                .padding(.leading, 16)
            }
        }
        .animation(.smooth(duration: 0.25), value: mode)
        .animation(.smooth(duration: 0.25), value: pickerWidth)
    }

    private func position(_ index: Int) -> ExerciseListItem.Position {
        if exercises.count == 1 { return .single }
        if index == 0 { return .first }
        if index == exercises.count - 1 { return .last }
        return .middle
    }
}

#if DEBUG
private struct AddExerciseViewPreviewHost: View {
    @State private var filter = AddExerciseFilter.muscle(.chest)
    @State private var picks: [UUID] = []
    @State private var deletedIDs: Set<UUID> = []
    @State private var mode = AddExerciseMode.normal

    private var isAMRAPOn: Bool { mode == .amrap }

    private var exercises: [Exercise] {
        ExerciseData.exercises
            .filter { !deletedIDs.contains($0.id) }
            .sorted { $0.name < $1.name }
            .filter(filter.includes)
            .filter { !isAMRAPOn || $0.fitsAMRAP }
    }

    private var addTitle: String {
        if isAMRAPOn { return picks.isEmpty ? "Create AMRAP" : "Create AMRAP · \(picks.count)" }
        return picks.isEmpty ? "Add Exercises" : "Add \(picks.count) Exercises · 1 set each"
    }

    var body: some View {
        NavigationStack {
            AddExerciseView(
                filter: $filter,
                listTitle: isAMRAPOn ? "Pick the moves in order" : "\(exercises.count) Exercises",
                exercises: exercises,
                selectedIDs: Set(picks),
                pickNumbers: isAMRAPOn
                    ? Dictionary(uniqueKeysWithValues: picks.enumerated().map { ($1, $0 + 1) })
                    : [:],
                showsModePicker: true,
                mode: Binding(get: { mode }, set: { if $0.isAvailable { mode = $0 } }),
                showsCardioChip: !isAMRAPOn,
                addTitle: addTitle,
                onToggleExercise: { id in
                    if let index = picks.firstIndex(of: id) { picks.remove(at: index) } else { picks.append(id) }
                },
                onDeleteExercise: { id in
                    deletedIDs.insert(id)
                    picks.removeAll { $0 == id }
                },
                onTapAdd: {},
            )
        }
    }
}
#Preview("Dark") {
    AddExerciseViewPreviewHost()
        .preferredColorScheme(.dark)
}

#Preview("Light") {
    AddExerciseViewPreviewHost()
        .preferredColorScheme(.light)
}
#endif
