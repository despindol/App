import Foundation
import SwiftData

/// Un entrenamiento realizado (o en curso).
/// Mientras `endDate` es `nil`, el entrenamiento está en curso.
@Model
final class WorkoutSession {
    /// Nombre de la rutina en el momento de entrenar (se copia para que el
    /// historial no cambie si luego editas o borras la rutina).
    var routineName: String
    var startDate: Date
    var endDate: Date?

    @Relationship(deleteRule: .cascade, inverse: \SessionExercise.session)
    var exercises: [SessionExercise] = []

    init(routineName: String, startDate: Date = .now) {
        self.routineName = routineName
        self.startDate = startDate
    }

    var isFinished: Bool { endDate != nil }

    /// Duración total. Si sigue en curso, cuenta hasta ahora.
    var duration: TimeInterval {
        (endDate ?? .now).timeIntervalSince(startDate)
    }

    var sortedExercises: [SessionExercise] {
        exercises.sorted { $0.sortIndex < $1.sortIndex }
    }

    var completedSetCount: Int {
        exercises.reduce(0) { $0 + $1.completedSets.count }
    }

    /// Volumen = suma de (peso × repeticiones) de las series completadas.
    var totalVolume: Double {
        exercises.reduce(0) { $0 + $1.volume }
    }
}
