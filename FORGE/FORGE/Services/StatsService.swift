import Foundation

/// Resumen de una semana: cuántos entrenamientos y cuánto tiempo.
struct WeekSummary: Identifiable {
    let weekStart: Date
    let workoutCount: Int
    let totalDuration: TimeInterval
    var id: Date { weekStart }
}

/// Un punto en la gráfica de evolución de un ejercicio (un entrenamiento).
struct ExerciseDataPoint: Identifiable {
    let date: Date
    /// Mayor peso usado ese día.
    let maxWeight: Double
    /// Repeticiones hechas con ese peso.
    let repsAtMaxWeight: Int
    let volume: Double
    var id: Date { date }
}

/// Una serie destacada (mejor marca).
struct BestSet {
    let weight: Double
    let reps: Int
    let date: Date
}

/// Cálculos de estadísticas. Son funciones puras: reciben entrenamientos y devuelven datos.
enum StatsService {

    /// Resumen de las últimas `weeks` semanas, de la más antigua a la actual.
    static func weeklySummaries(for sessions: [WorkoutSession], weeks: Int = 8, now: Date = .now) -> [WeekSummary] {
        let calendar = DateHelpers.calendar
        let currentWeekStart = DateHelpers.startOfWeek(for: now)

        return (0..<weeks).reversed().compactMap { offset in
            guard
                let start = calendar.date(byAdding: .weekOfYear, value: -offset, to: currentWeekStart),
                let end = calendar.date(byAdding: .weekOfYear, value: 1, to: start)
            else { return nil }

            let sessionsInWeek = sessions.filter { $0.isFinished && $0.startDate >= start && $0.startDate < end }
            return WeekSummary(
                weekStart: start,
                workoutCount: sessionsInWeek.count,
                totalDuration: sessionsInWeek.reduce(0) { $0 + $1.duration }
            )
        }
    }

    /// Nombres de todos los ejercicios con al menos una serie completada, en orden alfabético.
    static func exerciseNames(in sessions: [WorkoutSession]) -> [String] {
        var namesByKey: [String: String] = [:]
        for session in sessions {
            for exercise in session.exercises where !exercise.completedSets.isEmpty {
                let key = exercise.name.trimmingCharacters(in: .whitespaces).lowercased()
                if namesByKey[key] == nil {
                    namesByKey[key] = exercise.name.trimmingCharacters(in: .whitespaces)
                }
            }
        }
        return namesByKey.values.sorted { $0.localizedCompare($1) == .orderedAscending }
    }

    /// Evolución de un ejercicio, del entrenamiento más antiguo al más reciente.
    static func dataPoints(for exerciseName: String, in sessions: [WorkoutSession]) -> [ExerciseDataPoint] {
        sessions
            .filter(\.isFinished)
            .sorted { $0.startDate < $1.startDate }
            .compactMap { session in
                let sets = completedSets(of: exerciseName, in: session)
                guard let heaviest = heaviest(of: sets) else { return nil }
                return ExerciseDataPoint(
                    date: session.startDate,
                    maxWeight: heaviest.weight,
                    repsAtMaxWeight: heaviest.reps,
                    volume: sets.reduce(0) { $0 + $1.weight * Double($1.reps) }
                )
            }
    }

    /// Serie con más peso (en empate, la de más repeticiones).
    static func heaviestSet(for exerciseName: String, in sessions: [WorkoutSession]) -> BestSet? {
        var best: BestSet?
        for session in sessions where session.isFinished {
            for set in completedSets(of: exerciseName, in: session) {
                if let current = best, (set.weight, set.reps) <= (current.weight, current.reps) { continue }
                best = BestSet(weight: set.weight, reps: set.reps, date: session.startDate)
            }
        }
        return best
    }

    /// Serie con más repeticiones (en empate, la de más peso).
    static func mostRepsSet(for exerciseName: String, in sessions: [WorkoutSession]) -> BestSet? {
        var best: BestSet?
        for session in sessions where session.isFinished {
            for set in completedSets(of: exerciseName, in: session) {
                if let current = best, (set.reps, set.weight) <= (current.reps, current.weight) { continue }
                best = BestSet(weight: set.weight, reps: set.reps, date: session.startDate)
            }
        }
        return best
    }

    // MARK: - Ayudantes

    private static func completedSets(of exerciseName: String, in session: WorkoutSession) -> [ExerciseSet] {
        session.exercises
            .filter { WorkoutService.namesMatch($0.name, exerciseName) }
            .flatMap(\.completedSets)
    }

    private static func heaviest(of sets: [ExerciseSet]) -> ExerciseSet? {
        sets.max { ($0.weight, $0.reps) < ($1.weight, $1.reps) }
    }
}
