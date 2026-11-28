import Foundation
import HealthKit

/// The app's one door to Health for questions about past workouts: it asks
/// for permission, and reads what was recorded for a finished workout
/// (duration, heart rate, active calories, the heart-rate curve). Screens
/// reach it through their screen models (`Container.healthKitManager`).
/// The workout happening now is `LiveWorkoutManager`'s job.
///
/// Health never says whether reading was refused: a refused read just
/// comes back empty. So "no permission" and "no data" look the same here,
/// and callers treat a nil summary or a nil number as "don't show it".
@MainActor
final class HealthKitManager {
    let healthStore = HKHealthStore()

    private static let heartRate = HKQuantityType(.heartRate)
    private static let activeEnergy = HKQuantityType(.activeEnergyBurned)
    private static let beatsPerMinute = HKUnit.count().unitDivided(by: .minute())

    /// What FitTap saves (workouts, with heart rate and calories in them)
    /// and reads back.
    private let shareTypes: Set<HKSampleType> = [.workoutType(), heartRate, activeEnergy]
    private let readTypes: Set<HKObjectType> = [.workoutType(), heartRate, activeEnergy]

    /// Shows Health's permission sheet the first time; afterwards it returns
    /// at once without asking again. True when the question was answered,
    /// which says nothing about the answer.
    @discardableResult
    func requestAuthorization() async -> Bool {
        guard HKHealthStore.isHealthDataAvailable() else { return false }
        do {
            try await healthStore.requestAuthorization(toShare: shareTypes, read: readTypes)
            return true
        } catch {
            return false
        }
    }

    /// What Health holds for the workout saved under `id`
    /// (`WorkoutSession.healthKitWorkoutID`). Nil when Health doesn't have
    /// it: not synced from the Watch yet, deleted, or not readable.
    func summary(ofWorkout id: UUID) async -> WorkoutHealthSummary? {
        let workouts = HKSampleQueryDescriptor(
            predicates: [.workout(HKQuery.predicateForObject(with: id))],
            sortDescriptors: [],
            limit: 1,
        )
        guard let workout = try? await workouts.result(for: healthStore).first else { return nil }
        let heartRate = workout.statistics(for: Self.heartRate)
        return WorkoutHealthSummary(
            duration: workout.duration,
            averageHeartRate: heartRate?.averageQuantity()?.doubleValue(for: Self.beatsPerMinute),
            peakHeartRate: heartRate?.maximumQuantity()?.doubleValue(for: Self.beatsPerMinute),
            activeEnergy: workout.statistics(for: Self.activeEnergy)?.sumQuantity()?.doubleValue(for: .kilocalorie()),
            heartRate: await heartRateCurve(of: workout),
            isFromWatch: workout.sourceRevision.productType?.hasPrefix("Watch") ?? false,
        )
    }

    /// Every heart-rate reading taken during the workout, in time order.
    private func heartRateCurve(of workout: HKWorkout) async -> [WorkoutHealthSummary.HeartRatePoint] {
        let samples = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: Self.heartRate, predicate: HKQuery.predicateForObjects(from: workout))],
            sortDescriptors: [SortDescriptor(\.startDate)],
        )
        let readings = (try? await samples.result(for: healthStore)) ?? []
        return readings.map { sample in
            WorkoutHealthSummary.HeartRatePoint(
                date: sample.startDate,
                beatsPerMinute: sample.quantity.doubleValue(for: Self.beatsPerMinute),
            )
        }
    }
}
