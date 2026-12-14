import Foundation
import SwiftData

/// Crea la biblioteca básica de ejercicios y las cinco rutinas de ejemplo
/// la primera vez que se abre la app. Después todo es editable.
enum SeedDataService {
    private static let seededKey = "didSeedInitialData"

    /// Biblioteca básica: grupo muscular → ejercicios.
    private static let exerciseLibrary: [(group: String, names: [String])] = [
        ("Pecho", ["Press de banca", "Press inclinado con mancuernas", "Aperturas con mancuernas", "Cruce de poleas", "Fondos"]),
        ("Espalda", ["Dominadas", "Jalón al pecho", "Remo con barra", "Remo en polea baja", "Peso muerto"]),
        ("Pierna", ["Sentadilla", "Prensa de piernas", "Peso muerto rumano", "Extensión de cuádriceps", "Curl femoral", "Zancadas", "Elevación de talones"]),
        ("Hombro", ["Press militar", "Elevaciones laterales", "Pájaros", "Face pull"]),
        ("Bíceps", ["Curl con barra", "Curl con mancuernas", "Curl martillo"]),
        ("Tríceps", ["Extensión de tríceps en polea", "Press francés", "Extensión sobre la cabeza"]),
        ("Core", ["Plancha", "Crunch en polea"]),
    ]

    /// Plantilla de ejercicio de rutina: (nombre, series, repeticiones).
    private typealias Template = (name: String, sets: Int, reps: Int)

    /// Las cinco rutinas iniciales. Se programan de lunes (2) a viernes (6).
    private static let routines: [(name: String, weekday: Int, exercises: [Template])] = [
        ("Pecho y tríceps", 2, [
            ("Press de banca", 4, 8),
            ("Press inclinado con mancuernas", 3, 10),
            ("Aperturas con mancuernas", 3, 12),
            ("Extensión de tríceps en polea", 3, 12),
            ("Press francés", 3, 10),
        ]),
        ("Espalda y bíceps", 3, [
            ("Dominadas", 4, 8),
            ("Remo con barra", 4, 8),
            ("Jalón al pecho", 3, 10),
            ("Curl con barra", 3, 10),
            ("Curl martillo", 3, 12),
        ]),
        ("Pierna", 4, [
            ("Sentadilla", 4, 8),
            ("Prensa de piernas", 3, 10),
            ("Curl femoral", 3, 12),
            ("Extensión de cuádriceps", 3, 12),
            ("Elevación de talones", 4, 15),
        ]),
        ("Hombro y brazos", 5, [
            ("Press militar", 4, 8),
            ("Elevaciones laterales", 3, 12),
            ("Face pull", 3, 15),
            ("Curl con mancuernas", 3, 10),
            ("Extensión sobre la cabeza", 3, 12),
        ]),
        ("Pierna", 6, [
            ("Peso muerto rumano", 4, 8),
            ("Zancadas", 3, 10),
            ("Prensa de piernas", 3, 12),
            ("Curl femoral", 3, 12),
            ("Elevación de talones", 4, 15),
        ]),
    ]

    static func seedIfNeeded(context: ModelContext) {
        guard !UserDefaults.standard.bool(forKey: seededKey) else { return }

        // Si ya hay datos (p. ej. se reinició UserDefaults), no duplicamos nada.
        let existingRoutines = (try? context.fetchCount(FetchDescriptor<Routine>())) ?? 0
        let existingExercises = (try? context.fetchCount(FetchDescriptor<Exercise>())) ?? 0
        if existingRoutines == 0 && existingExercises == 0 {
            insertExercises(context: context)
            insertRoutines(context: context)
            try? context.save()
        }

        UserDefaults.standard.set(true, forKey: seededKey)
    }

    private static func insertExercises(context: ModelContext) {
        for entry in exerciseLibrary {
            for name in entry.names {
                context.insert(Exercise(name: name, muscleGroup: entry.group))
            }
        }
    }

    private static func insertRoutines(context: ModelContext) {
        for (routineIndex, template) in routines.enumerated() {
            let routine = Routine(name: template.name, sortIndex: routineIndex, weekday: template.weekday)
            context.insert(routine)

            for (exerciseIndex, exercise) in template.exercises.enumerated() {
                let routineExercise = RoutineExercise(
                    name: exercise.name,
                    sortIndex: exerciseIndex,
                    targetSets: exercise.sets,
                    targetReps: exercise.reps
                )
                routine.exercises.append(routineExercise)
            }
        }
    }
}
