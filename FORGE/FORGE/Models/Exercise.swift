import Foundation
import SwiftData

/// Un ejercicio de la biblioteca. Se usa para elegir ejercicios
/// al crear rutinas o al añadirlos durante un entrenamiento.
@Model
final class Exercise {
    var name: String
    var muscleGroup: String
    /// `true` si lo creó el usuario (no viene en los datos iniciales).
    var isCustom: Bool

    init(name: String, muscleGroup: String, isCustom: Bool = false) {
        self.name = name
        self.muscleGroup = muscleGroup
        self.isCustom = isCustom
    }
}

/// Grupos musculares disponibles. Son simples textos para mantener el modelo sencillo.
enum MuscleGroup {
    static let all = ["Pecho", "Espalda", "Pierna", "Hombro", "Bíceps", "Tríceps", "Core", "Otro"]
}
