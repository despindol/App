import Foundation
import SwiftData

/// Una serie: su propio peso, repeticiones y estado de completado.
@Model
final class ExerciseSet {
    var sortIndex: Int
    /// Peso en kg.
    var weight: Double
    var reps: Int
    var isCompleted: Bool
    var exercise: SessionExercise?

    init(sortIndex: Int, weight: Double, reps: Int, isCompleted: Bool = false) {
        self.sortIndex = sortIndex
        self.weight = weight
        self.reps = reps
        self.isCompleted = isCompleted
    }
}
