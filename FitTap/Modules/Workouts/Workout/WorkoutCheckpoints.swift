import Foundation
import NavigatorUI

struct WorkoutCheckpoints: NavigationCheckpoints {
    /// Exercises picked in Add Exercise, in list order.
    static var addExercises: NavigationCheckpoint<[UUID]> { checkpoint() }
    /// Moves picked in Add Exercise's AMRAP mode, in the order tapped.
    static var addAMRAP: NavigationCheckpoint<AMRAPPick> { checkpoint() }
}
