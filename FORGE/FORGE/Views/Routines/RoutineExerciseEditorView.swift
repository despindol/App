import SwiftUI

/// Edita un ejercicio dentro de una rutina: nombre, series, repeticiones y peso inicial.
struct RoutineExerciseEditorView: View {
    @Bindable var exercise: RoutineExercise

    var body: some View {
        Form {
            Section("Ejercicio") {
                TextField("Nombre", text: $exercise.name)
            }
            .listRowBackground(Theme.card)

            Section {
                Stepper(value: $exercise.targetSets, in: 1...20) {
                    labeledValue("Series", "\(exercise.targetSets)")
                }
                Stepper(value: $exercise.targetReps, in: 1...100) {
                    labeledValue("Repeticiones", "\(exercise.targetReps)")
                }
                HStack {
                    Text("Peso inicial (kg)")
                    Spacer()
                    NumberField(placeholder: "0", value: $exercise.startingWeight)
                        .frame(width: 110)
                }
            } header: {
                Text("Objetivo")
            } footer: {
                Text("El peso inicial solo se usa si aún no hay registros de este ejercicio. Después se usa el último peso que levantaste.")
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle(exercise.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Listo") { dismissKeyboard() }
            }
        }
    }

    private func labeledValue(_ title: String, _ value: String) -> some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .font(.body.monospacedDigit().weight(.semibold))
        }
    }
}
