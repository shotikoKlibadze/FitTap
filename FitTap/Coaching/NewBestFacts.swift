import Foundation

/// A new best as the coach's words need it: already formatted, so the
/// language model is handed finished strings and never works anything out
/// or sees a number it could get wrong. Built from a `NewBest` and its
/// exercise.
struct NewBestFacts: Hashable, Sendable {
    let exerciseName: String
    let kind: NewBest.Kind
    /// "22.5 kg × 6", "BW + 5 kg × 8", "1:30 min".
    let newSet: String
    /// The best it beat, written the same way.
    let previousSet: String
    /// How long the old best stood: "3 weeks", "5 days", "2 months".
    let stood: String

    init(best: NewBest, exercise: Exercise?) {
        exerciseName = exercise?.name ?? "This exercise"
        kind = best.kind
        newSet = Self.text(of: best.set, exercise: exercise)
        previousSet = Self.text(of: best.previous, exercise: exercise)
        stood = Self.span(from: best.previous.loggedAt, to: best.set.loggedAt)
    }

    /// "22.5 kg × 6" (per side or per hand as entered), "BW + 5 kg × 8",
    /// "BW × 12", or a hold's "1:30 min".
    private static func text(of set: LoggedSet, exercise: Exercise?) -> String {
        switch exercise?.kind {
        case .hold:
            return HoldTimeFormatter.text(set.duration ?? 0)
        case .bodyweight:
            return "\(LoadDisplayFormatter.bodyweightDisplayString(added: set.weight, unit: .kg)) × \(set.reps)"
        case .weightlifting, .cardio, nil:
            let weight = set.weight.map { "\(LoadDisplayFormatter.trimmed($0)) kg" } ?? "BW"
            return "\(weight) × \(set.reps)"
        }
    }

    /// Days under two weeks, weeks under two months, then months.
    private static func span(from start: Date, to end: Date) -> String {
        let days = max(1, WeekCalendar.calendar.dateComponents([.day], from: start, to: end).day ?? 1)
        switch days {
        case ..<14: return days == 1 ? "1 day" : "\(days) days"
        case ..<60: return "\(days / 7) weeks"
        default: return "\(days / 30) months"
        }
    }
}

#if DEBUG
extension NewBestFacts {
    static let sample = NewBestFacts(
        best: NewBest(
            exerciseID: UUID(),
            sessionID: UUID(),
            set: LoggedSet(exerciseID: UUID(), sessionID: UUID(), reps: 6, weight: 22.5, duration: nil, failed: false, loggedAt: .now),
            previous: LoggedSet(exerciseID: UUID(), sessionID: UUID(), reps: 10, weight: 20, duration: nil, failed: false, loggedAt: .now.addingTimeInterval(-21 * 86_400)),
        ),
        exercise: nil,
    )
}
#endif
