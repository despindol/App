import Foundation
import SwiftData

/// Lo último que hiciste en un ejercicio (la última serie completada).
struct LastPerformance {
    let weight: Double
    let reps: Int
    let date: Date
}

/// Toda la lógica para crear, modificar y cerrar entrenamientos.
/// Las vistas llaman a estas funciones en lugar de manipular los modelos directamente.
enum WorkoutService {

    // MARK: - Iniciar

    /// Crea un entrenamiento a partir de una rutina.
    /// Cada serie se rellena con el último peso usado (o el peso inicial de la rutina)
    /// y las repeticiones objetivo, para que registrar sea casi solo tocar ✓.
    static func startSession(from routine: Routine, context: ModelContext) -> WorkoutSession {
        let session = WorkoutSession(routineName: routine.name)
        context.insert(session)

        for (index, routineExercise) in routine.sortedExercises.enumerated() {
            let last = lastPerformance(of: routineExercise.name, context: context)
            let exercise = SessionExercise(name: routineExercise.name, sortIndex: index)
            session.exercises.append(exercise)

            let weight = last?.weight ?? routineExercise.startingWeight
            for setIndex in 0..<max(1, routineExercise.targetSets) {
                exercise.sets.append(ExerciseSet(sortIndex: setIndex, weight: weight, reps: routineExercise.targetReps))
            }
        }

        save(context)
        return session
    }

    // MARK: - Editar durante el entrenamiento

    static func addExercise(named name: String, to session: WorkoutSession, context: ModelContext) {
        let last = lastPerformance(of: name, context: context)
        let nextIndex = (session.exercises.map(\.sortIndex).max() ?? -1) + 1
        let exercise = SessionExercise(name: name, sortIndex: nextIndex)
        session.exercises.append(exercise)

        for setIndex in 0..<3 {
            exercise.sets.append(ExerciseSet(sortIndex: setIndex, weight: last?.weight ?? 0, reps: last?.reps ?? 10))
        }
        save(context)
    }

    static func removeExercise(_ exercise: SessionExercise, from session: WorkoutSession, context: ModelContext) {
        session.exercises.removeAll { $0.persistentModelID == exercise.persistentModelID }
        context.delete(exercise)
        save(context)
    }

    /// Añade una serie copiando el peso y las repeticiones de la última.
    static func addSet(to exercise: SessionExercise, context: ModelContext) {
        let previous = exercise.sortedSets.last
        let nextIndex = (previous?.sortIndex ?? -1) + 1
        exercise.sets.append(ExerciseSet(sortIndex: nextIndex, weight: previous?.weight ?? 0, reps: previous?.reps ?? 10))
        save(context)
    }

    static func deleteSet(_ set: ExerciseSet, from exercise: SessionExercise, context: ModelContext) {
        exercise.sets.removeAll { $0.persistentModelID == set.persistentModelID }
        context.delete(set)
        save(context)
    }

    // MARK: - Terminar

    /// Cierra el entrenamiento. Las series sin completar se descartan,
    /// y también los ejercicios que se quedan sin series.
    static func finish(_ session: WorkoutSession, context: ModelContext) {
        for exercise in session.exercises {
            for set in exercise.sets where !set.isCompleted {
                deleteSet(set, from: exercise, context: context)
            }
        }
        for exercise in session.exercises where exercise.sets.isEmpty {
            removeExercise(exercise, from: session, context: context)
        }
        session.endDate = .now
        save(context)
    }

    static func discard(_ session: WorkoutSession, context: ModelContext) {
        context.delete(session)
        save(context)
    }

    // MARK: - Consultas

    /// Busca la última serie completada de un ejercicio en entrenamientos terminados.
    static func lastPerformance(of exerciseName: String, context: ModelContext) -> LastPerformance? {
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.endDate != nil },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        guard let sessions = try? context.fetch(descriptor) else { return nil }

        for session in sessions {
            let match = session.exercises.first { namesMatch($0.name, exerciseName) }
            if let set = match?.completedSets.last {
                return LastPerformance(weight: set.weight, reps: set.reps, date: session.startDate)
            }
        }
        return nil
    }

    /// Compara nombres de ejercicio sin distinguir mayúsculas ni espacios extra.
    static func namesMatch(_ first: String, _ second: String) -> Bool {
        first.trimmingCharacters(in: .whitespaces)
            .caseInsensitiveCompare(second.trimmingCharacters(in: .whitespaces)) == .orderedSame
    }

    // MARK: - Guardado

    /// SwiftData guarda solo de vez en cuando; guardamos explícitamente tras cada
    /// cambio importante para no perder nada si la app se cierra.
    static func save(_ context: ModelContext) {
        do {
            try context.save()
        } catch {
            print("FORGE: error al guardar: \(error)")
        }
    }
}
