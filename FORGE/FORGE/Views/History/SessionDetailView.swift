import SwiftUI

/// Detalle de un entrenamiento terminado.
struct SessionDetailView: View {
    let session: WorkoutSession

    var body: some View {
        List {
            Section {
                detailRow("Rutina", session.routineName)
                detailRow("Fecha", Formatters.longDate(session.startDate))
                if let endDate = session.endDate {
                    detailRow("Horario", "\(Formatters.time(session.startDate)) – \(Formatters.time(endDate))")
                }
                detailRow("Duración", Formatters.duration(session.duration))
                detailRow("Volumen total", Formatters.volume(session.totalVolume))
            }
            .listRowBackground(Theme.card)

            ForEach(session.sortedExercises) { exercise in
                Section {
                    ForEach(Array(exercise.completedSets.enumerated()), id: \.element.id) { index, set in
                        HStack {
                            Text("Serie \(index + 1)")
                                .foregroundStyle(Theme.secondaryText)
                            Spacer()
                            Text(Formatters.set(weight: set.weight, reps: set.reps))
                                .font(.body.monospacedDigit())
                        }
                    }
                } header: {
                    HStack {
                        Text(exercise.name)
                            .font(.headline)
                            .foregroundStyle(.white)
                        Spacer()
                        Text("\(exercise.completedSets.count) series")
                            .font(.caption)
                            .foregroundStyle(Theme.secondaryText)
                    }
                    .textCase(nil)
                }
                .listRowBackground(Theme.card)
            }
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle(session.routineName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private func detailRow(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
                .foregroundStyle(Theme.secondaryText)
            Spacer()
            Text(value)
                .multilineTextAlignment(.trailing)
        }
    }
}
