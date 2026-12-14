import Foundation
import SwiftData

/// Una rutina (plantilla) de entrenamiento, p. ej. "Pecho y tríceps".
@Model
final class Routine {
    var name: String
    /// Posición en la lista de rutinas.
    var sortIndex: Int
    /// Día de la semana en que está programada (1 = domingo … 7 = sábado,
    /// igual que `Calendar`). `nil` si no tiene día asignado.
    var weekday: Int?

    @Relationship(deleteRule: .cascade, inverse: \RoutineExercise.routine)
    var exercises: [RoutineExercise] = []

    init(name: String, sortIndex: Int, weekday: Int? = nil) {
        self.name = name
        self.sortIndex = sortIndex
        self.weekday = weekday
    }

    /// SwiftData no garantiza el orden de las relaciones, por eso ordenamos con `sortIndex`.
    var sortedExercises: [RoutineExercise] {
        exercises.sorted { $0.sortIndex < $1.sortIndex }
    }
}
