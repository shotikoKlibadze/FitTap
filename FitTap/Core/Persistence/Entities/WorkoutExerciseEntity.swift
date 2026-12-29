import Foundation
import SwiftData

/// One exercise inside a stored workout or session. Maps to
/// `WorkoutExercise`. The same type serves both, so the mapping and the
/// child diff are written once; exactly one of `template` and `session` is
/// set.
///
/// Cardio is flattened into plain columns rather than a nested value, so
/// stats can filter on it ("running distance over time").
@Model
final class WorkoutExerciseEntity {
    #Index<WorkoutExerciseEntity>([\.exerciseID])

    var id: UUID = UUID()
    /// The catalog exercise, as a plain id: history must outlive a deleted
    /// exercise, and a relationship would be cleared with it.
    var exerciseID: UUID = UUID()
    var order: Int = 0
    /// `Effort` raw value; nil until rated.
    var effortRaw: String?

    /// Cardio, present when `cardioDuration` is set. See `CardioEntry`.
    var cardioDuration: Double?
    /// Retired 2026-12-10 with speed on cardio; nothing reads or writes it.
    /// Kept so existing stores still open against this schema.
    var cardioSpeedKmh: Double?
    var cardioDistanceMeters: Double?
    var cardioCount: Int?
    var cardioStartedAt: Date?
    var cardioAverageHeartRate: Double?
    var cardioZoneSeconds: [Double]?
    var cardioZoneLowerBounds: [Double]?
    var cardioZoneMeters: [Double]?
    var cardioActiveEnergy: Double?
    /// `CardioEntry.timeline` as JSON: a few hundred samples on a long run.
    /// Stored as data so the shape of a sample can change without a
    /// schema change.
    @Attribute(.externalStorage) var cardioTimelineData: Data?

    /// An AMRAP block, present when `amrapMinutes` is set. See `AMRAPEntry`.
    var amrapMinutes: Int?
    /// Rounds completed; nil until logged. A column so stats can chart it.
    var amrapRounds: Int?
    /// `AMRAPEntry.moves` as JSON: a handful of moves, only ever read with
    /// their block.
    var amrapMovesData: Data?
    /// `AMRAPEntry.run` as JSON: the count in progress, so a workout left
    /// mid-AMRAP comes back with its rounds and its clock.
    var amrapRunData: Data?

    var template: WorkoutTemplateEntity?
    var session: WorkoutSessionEntity?

    @Relationship(deleteRule: .cascade, inverse: \SetEntryEntity.workoutExercise)
    var sets: [SetEntryEntity]? = []

    init(id: UUID) {
        self.id = id
    }
}
