import SwiftUI
import SwiftData
import Charts

/// Estadísticas sencillas: semanas, tiempo, volumen por sesión y progreso por ejercicio.
/// (Se llama `ProgressTabView` para no chocar con `ProgressView` de SwiftUI.)
struct ProgressTabView: View {
    @Query(
        filter: #Predicate<WorkoutSession> { $0.endDate != nil },
        sort: \WorkoutSession.startDate,
        order: .reverse
    ) private var sessions: [WorkoutSession]

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    ContentUnavailableView(
                        "Sin datos todavía",
                        systemImage: "chart.line.uptrend.xyaxis",
                        description: Text("Termina tu primer entrenamiento para ver tu progreso.")
                    )
                } else {
                    content
                }
            }
            .background(Theme.background)
            .navigationTitle("Progreso")
        }
    }

    private var content: some View {
        let weeks = StatsService.weeklySummaries(for: sessions)
        let recentSessions = Array(sessions.prefix(12).reversed())

        return List {
            Section("Entrenamientos por semana") {
                Chart(weeks) { week in
                    BarMark(
                        x: .value("Semana", week.weekStart, unit: .weekOfYear),
                        y: .value("Entrenamientos", week.workoutCount)
                    )
                    .foregroundStyle(Theme.accent)
                }
                .chartYAxis { AxisMarks(values: .automatic(desiredCount: 4)) }
                .frame(height: 160)
                .padding(.vertical, 8)
            }
            .listRowBackground(Theme.card)

            Section("Tiempo entrenado por semana (min)") {
                Chart(weeks) { week in
                    BarMark(
                        x: .value("Semana", week.weekStart, unit: .weekOfYear),
                        y: .value("Minutos", week.totalDuration / 60)
                    )
                    .foregroundStyle(Theme.accent.opacity(0.7))
                }
                .frame(height: 160)
                .padding(.vertical, 8)
            }
            .listRowBackground(Theme.card)

            Section("Volumen por sesión (kg)") {
                Chart(recentSessions) { session in
                    LineMark(
                        x: .value("Fecha", session.startDate),
                        y: .value("Volumen", session.totalVolume)
                    )
                    .foregroundStyle(Theme.accent)
                    PointMark(
                        x: .value("Fecha", session.startDate),
                        y: .value("Volumen", session.totalVolume)
                    )
                    .foregroundStyle(Theme.accent)
                }
                .frame(height: 180)
                .padding(.vertical, 8)
            }
            .listRowBackground(Theme.card)

            Section("Ejercicios") {
                ForEach(StatsService.exerciseNames(in: sessions), id: \.self) { name in
                    NavigationLink {
                        ExerciseProgressView(exerciseName: name, sessions: sessions)
                    } label: {
                        ExerciseRecordRow(name: name, sessions: sessions)
                    }
                }
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
    }
}

/// Fila con el nombre del ejercicio y su mejor marca de peso.
private struct ExerciseRecordRow: View {
    let name: String
    let sessions: [WorkoutSession]

    var body: some View {
        HStack {
            Text(name)
            Spacer()
            if let best = StatsService.heaviestSet(for: name, in: sessions) {
                Text(Formatters.set(weight: best.weight, reps: best.reps))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Theme.secondaryText)
            }
        }
    }
}
