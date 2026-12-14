import SwiftUI
import SwiftData

/// Editor de una rutina. Los cambios se guardan automáticamente.
struct RoutineEditorView: View {
    @Bindable var routine: Routine
    @Environment(\.modelContext) private var context
    @Environment(WorkoutPresenter.self) private var presenter

    @State private var showingExercisePicker = false

    var body: some View {
        Form {
            Section {
                Button {
                    presenter.startWorkout(from: routine, context: context)
                } label: {
                    Label("Iniciar entrenamiento", systemImage: "play.fill")
                }
                .buttonStyle(.primary)
                .disabled(routine.exercises.isEmpty)
                .listRowBackground(Color.clear)
                .listRowInsets(EdgeInsets())
            }

            Section("Nombre") {
                TextField("Nombre de la rutina", text: $routine.name)
            }
            .listRowBackground(Theme.card)

            Section {
                Picker("Día", selection: $routine.weekday) {
                    Text("Sin día").tag(Int?.none)
                    ForEach(DateHelpers.weekdaysMondayFirst, id: \.self) { weekday in
                        Text(DateHelpers.weekdayName(weekday)).tag(Int?.some(weekday))
                    }
                }
            } header: {
                Text("Programación")
            } footer: {
                Text("Aparecerá en Inicio como entrenamiento del día.")
            }
            .listRowBackground(Theme.card)

            Section("Ejercicios") {
                ForEach(routine.sortedExercises) { exercise in
                    NavigationLink {
                        RoutineExerciseEditorView(exercise: exercise)
                    } label: {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(exercise.name)
                            Text(targetSummary(for: exercise))
                                .font(.subheadline.monospacedDigit())
                                .foregroundStyle(Theme.secondaryText)
                        }
                        .padding(.vertical, 4)
                    }
                }
                .onMove(perform: moveExercises)
                .onDelete(perform: deleteExercises)

                Button {
                    showingExercisePicker = true
                } label: {
                    Label("Agregar ejercicio", systemImage: "plus")
                }
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle(routine.name.isEmpty ? "Rutina" : routine.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            // Activa el modo edición para reordenar con los tiradores ≡.
            EditButton()
        }
        .sheet(isPresented: $showingExercisePicker) {
            ExercisePickerView { name in
                addExercise(named: name)
            }
        }
    }

    private func targetSummary(for exercise: RoutineExercise) -> String {
        var text = "\(exercise.targetSets) × \(exercise.targetReps)"
        if exercise.startingWeight > 0 {
            text += " · \(Formatters.weight(exercise.startingWeight)) kg"
        }
        return text
    }

    private func addExercise(named name: String) {
        let nextIndex = (routine.exercises.map(\.sortIndex).max() ?? -1) + 1
        routine.exercises.append(RoutineExercise(name: name, sortIndex: nextIndex))
        WorkoutService.save(context)
    }

    private func moveExercises(from source: IndexSet, to destination: Int) {
        var ordered = routine.sortedExercises
        ordered.move(fromOffsets: source, toOffset: destination)
        for (index, exercise) in ordered.enumerated() {
            exercise.sortIndex = index
        }
        WorkoutService.save(context)
    }

    private func deleteExercises(at offsets: IndexSet) {
        let ordered = routine.sortedExercises
        for index in offsets {
            let exercise = ordered[index]
            routine.exercises.removeAll { $0.persistentModelID == exercise.persistentModelID }
            context.delete(exercise)
        }
        // Reasignamos posiciones para que sigan siendo consecutivas.
        for (index, exercise) in routine.sortedExercises.enumerated() {
            exercise.sortIndex = index
        }
        WorkoutService.save(context)
    }
}
