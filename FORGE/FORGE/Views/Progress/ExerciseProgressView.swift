import SwiftUI
import Charts

/// Evolución de un ejercicio: gráfica del peso máximo por sesión y mejores marcas.
struct ExerciseProgressView: View {
    let exerciseName: String
    let sessions: [WorkoutSession]

    var body: some View {
        let points = StatsService.dataPoints(for: exerciseName, in: sessions)
        let heaviest = StatsService.heaviestSet(for: exerciseName, in: sessions)
        let mostReps = StatsService.mostRepsSet(for: exerciseName, in: sessions)

        List {
            Section("Mejores marcas") {
                if let heaviest {
                    recordRow("Mayor peso", heaviest)
                }
                if let mostReps {
                    recordRow("Más repeticiones", mostReps)
                }
            }
            .listRowBackground(Theme.card)

            Section("Peso máximo por sesión (kg)") {
                Chart(points) { point in
                    LineMark(
                        x: .value("Fecha", point.date),
                        y: .value("Peso", point.maxWeight)
                    )
                    .foregroundStyle(Theme.accent)
                    PointMark(
                        x: .value("Fecha", point.date),
                        y: .value("Peso", point.maxWeight)
                    )
                    .foregroundStyle(Theme.accent)
                }
                .frame(height: 200)
                .padding(.vertical, 8)
            }
            .listRowBackground(Theme.card)

            Section("Sesiones") {
                ForEach(Array(points.reversed())) { point in
                    HStack {
                        Text(Formatters.shortDate(point.date))
                            .foregroundStyle(Theme.secondaryText)
                        Spacer()
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(Formatters.set(weight: point.maxWeight, reps: point.repsAtMaxWeight))
                            Text("Volumen \(Formatters.volume(point.volume))")
                                .font(.caption)
                                .foregroundStyle(Theme.secondaryText)
                        }
                        .font(.body.monospacedDigit())
                    }
                }
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle(exerciseName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func recordRow(_ title: String, _ record: BestSet) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                Text(Formatters.shortDate(record.date))
                    .font(.caption)
                    .foregroundStyle(Theme.secondaryText)
            }
            Spacer()
            Text(Formatters.set(weight: record.weight, reps: record.reps))
                .font(.headline.monospacedDigit())
                .foregroundStyle(Theme.accent)
        }
    }
}
