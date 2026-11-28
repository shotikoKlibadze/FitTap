import FactoryKit

extension Container {
    // Registrations live here — one file for the whole dependency graph.

    /// The database. Only stores use it; screens and screen models never do.
    @MainActor
    var swiftDataManager: Factory<SwiftDataManager> {
        self { MainActor.assumeIsolated { SwiftDataManager() } }
            .singleton
    }

    /// Built-in and user-created exercises, shared by every screen that
    /// lists or looks up exercises.
    @MainActor
    var exerciseStore: Factory<ExerciseStore> {
        self { MainActor.assumeIsolated { ExerciseStore() } }
            .singleton
    }

    /// Workout templates — what the Workouts tab lists and Home plans from.
    @MainActor
    var workoutStore: Factory<WorkoutStore> {
        self { MainActor.assumeIsolated { WorkoutStore() } }
            .singleton
    }

    /// Dated sessions — planned, done and missed — behind the Home week strip.
    @MainActor
    var workoutSessionStore: Factory<WorkoutSessionStore> {
        self { MainActor.assumeIsolated { WorkoutSessionStore() } }
            .singleton
    }

    /// Sets per muscle group, progression and cardio minutes, read from the
    /// logged sessions — what the Stats tab shows.
    @MainActor
    var statsStore: Factory<StatsStore> {
        self { MainActor.assumeIsolated { StatsStore() } }
            .singleton
    }

    /// Sends the week to the Apple Watch app whenever the sessions change.
    @MainActor
    var watchSyncManager: Factory<WatchSyncManager> {
        self { MainActor.assumeIsolated { WatchSyncManager() } }
            .singleton
    }

    /// Health permission and what Health recorded for finished workouts.
    @MainActor
    var healthKitManager: Factory<HealthKitManager> {
        self { MainActor.assumeIsolated { HealthKitManager() } }
            .singleton
    }

    /// The workout happening now: recorded by the Watch and mirrored here,
    /// or recorded here without one; keeps sets in step with the Watch.
    @MainActor
    var liveWorkoutManager: Factory<LiveWorkoutManager> {
        self { MainActor.assumeIsolated { LiveWorkoutManager() } }
            .singleton
    }

    /// The language model behind the coach's words. One owner, so the
    /// model it loads ahead of time is there for whichever screen asks next.
    @MainActor
    var coachAI: Factory<CoachAI> {
        self { MainActor.assumeIsolated { CoachAI() } }
            .singleton
    }
}
