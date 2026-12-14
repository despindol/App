import Foundation
import SwiftData

/// Un ejercicio dentro de una rutina, con su objetivo de series, repeticiones y peso inicial.
///
/// Guarda el nombre como texto (en vez de enlazar a `Exercise`) para que puedas
/// renombrarlo dentro de la rutina sin afectar a la biblioteca.
@Model
final class RoutineExercise {
    var name: String
    var sortIndex: Int
    var targetSets: Int
    var targetReps: Int
    /// Peso (kg) con el que empezar si todavía no hay registros previos de este ejercicio.
    var startingWeight: Double
    var routine: Routine?

    init(name: String, sortIndex: Int, targetSets: Int = 3, targetReps: Int = 10, startingWeight: Double = 0) {
        self.name = name
        self.sortIndex = sortIndex
        self.targetSets = targetSets
        self.targetReps = targetReps
        self.startingWeight = startingWeight
    }
}
