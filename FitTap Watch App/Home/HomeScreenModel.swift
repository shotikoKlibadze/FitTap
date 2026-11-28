import Foundation
import Observation
import SwiftUI

/// This week as the Watch shows it: the phone's workouts laid onto Monday to
/// Sunday of the Watch's own today, and the one selected day.
@MainActor
@Observable
final class HomeScreenModel {
    private let store: WatchStore
    private let workoutManager: WatchWorkoutManager
    private let calendar = WeekCalendar.calendar
    private(set) var selectedDay: Date
    var destination: HomeScreenDestination?

    init(store: WatchStore, workoutManager: WatchWorkoutManager) {
        self.store = store
        self.workoutManager = workoutManager
        selectedDay = WeekCalendar.calendar.startOfDay(for: .now)
    }

    /// A workout is running, started here or on the iPhone; it shows over
    /// Home. Closing it from outside (the system's ✕) cancels it.
    var isWorkingOut: Bool {
        get { workoutManager.workout != nil }
        set { if !newValue { workoutManager.cancel() } }
    }

    private var today: Date {
        calendar.startOfDay(for: .now)
    }

    var days: [WatchStripDay] {
        let letters = calendar.veryShortWeekdaySymbols
        return WeekCalendar.days(ofWeekStarting: WeekCalendar.startOfWeek(containing: today)).map { date in
            let workout = workouts(on: date).first
            return WatchStripDay(
                id: date,
                letter: letters[calendar.component(.weekday, from: date) - 1],
                number: calendar.component(.day, from: date),
                dotColor: workout.map { Color($0.color) },
                status: workout.map(status(of:)) ?? (date < today ? .passed : .free),
                isToday: date == today,
                isSelected: date == selectedDay,
            )
        }
    }

    /// The selected day's workouts.
    var workouts: [WatchWorkoutItem] {
        workouts(on: selectedDay).map { workout in
            WatchWorkoutItem(workout: workout, status: status(of: workout))
        }
    }

    var dayTitle: String {
        selectedDay == today ? "Today" : selectedDay.formatted(.dateTime.weekday(.abbreviated).month(.abbreviated).day())
    }

    /// Today or a later day with nothing on it can take a workout.
    var canAddWorkout: Bool {
        selectedDay >= today && workouts(on: selectedDay).isEmpty
    }

    func didSelectDay(_ day: Date) {
        selectedDay = day
    }

    /// Opens the user's workouts, to add one to the selected day.
    func didTapAddWorkout() {
        destination = .chooseWorkout(day: selectedDay)
    }

    /// A workout was added to the day: back to Home, past both the picker
    /// and the workout's details.
    func didFinishAdding() {
        destination = nil
    }

    func didDeleteWorkout(_ workoutID: UUID) {
        store.remove(workoutID)
    }

    func didTapStart(_ workoutID: UUID) {
        guard let workout = store.week.workouts.first(where: { $0.id == workoutID }) else { return }
        workoutManager.start(workout)
    }

    private func workouts(on day: Date) -> [WatchWorkout] {
        store.week.workouts.filter { calendar.isDate($0.day, inSameDayAs: day) }
    }

    private func status(of workout: WatchWorkout) -> WatchDayStatus {
        if workout.isDone { return .done }
        return workout.day < today ? .missed : .planned
    }
}
