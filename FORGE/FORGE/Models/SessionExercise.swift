import Foundation
import SwiftData

/// Un ejercicio dentro de un entrenamiento concreto.
@Model
final class SessionExercise {
    var name: String
    var sortIndex: Int
    var session: WorkoutSession?

    @Relationship(deleteRule: .cascade, inverse: \ExerciseSet.exercise)
    var sets: [ExerciseSet] = []

    init(name: String, sortIndex: Int) {
        self.name = name
        self.sortIndex = sortIndex
    }

    var sortedSets: [ExerciseSet] {
        sets.sorted { $0.sortIndex < $1.sortIndex }
    }

    var completedSets: [ExerciseSet] {
        sortedSets.filter(\.isCompleted)
    }

    var volume: Double {
        completedSets.reduce(0) { $0 + $1.weight * Double($1.reps) }
    }
}
