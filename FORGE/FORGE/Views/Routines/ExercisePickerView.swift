import SwiftUI
import SwiftData

/// Selector de ejercicios de la biblioteca, agrupados por músculo, con búsqueda
/// y opción de crear uno personalizado. Se usa en rutinas y durante el entrenamiento.
struct ExercisePickerView: View {
    let onSelect: (String) -> Void

    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Exercise.name) private var exercises: [Exercise]
    @State private var searchText = ""

    private var filteredExercises: [Exercise] {
        guard !searchText.isEmpty else { return exercises }
        return exercises.filter { $0.name.localizedCaseInsensitiveContains(searchText) }
    }

    /// Grupos musculares que tienen al menos un ejercicio tras filtrar.
    private var visibleGroups: [String] {
        let groupsInUse = Set(filteredExercises.map(\.muscleGroup))
        let known = MuscleGroup.all.filter { groupsInUse.contains($0) }
        let unknown = groupsInUse.subtracting(MuscleGroup.all).sorted()
        return known + unknown
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink {
                        NewExerciseView(initialName: searchText) { name in
                            select(name)
                        }
                    } label: {
                        Label("Crear ejercicio personalizado", systemImage: "plus")
                    }
                }
                .listRowBackground(Theme.card)

                ForEach(visibleGroups, id: \.self) { group in
                    Section(group) {
                        ForEach(filteredExercises.filter { $0.muscleGroup == group }) { exercise in
                            Button {
                                select(exercise.name)
                            } label: {
                                Text(exercise.name)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .contentShape(Rectangle())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .listRowBackground(Theme.card)
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .searchable(text: $searchText, prompt: "Buscar ejercicio")
            .navigationTitle("Ejercicios")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }

    private func select(_ name: String) {
        onSelect(name)
        dismiss()
    }
}

/// Formulario para crear un ejercicio personalizado en la biblioteca.
struct NewExerciseView: View {
    let onCreate: (String) -> Void

    @Environment(\.modelContext) private var context
    @Query private var exercises: [Exercise]
    @State private var name: String
    @State private var muscleGroup = MuscleGroup.all[0]

    init(initialName: String = "", onCreate: @escaping (String) -> Void) {
        self.onCreate = onCreate
        _name = State(initialValue: initialName)
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    var body: some View {
        Form {
            Section("Nombre") {
                TextField("Ej. Press Arnold", text: $name)
            }
            .listRowBackground(Theme.card)

            Section("Grupo muscular") {
                Picker("Grupo", selection: $muscleGroup) {
                    ForEach(MuscleGroup.all, id: \.self) { Text($0).tag($0) }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            }
            .listRowBackground(Theme.card)
        }
        .scrollContentBackground(.hidden)
        .background(Theme.background)
        .navigationTitle("Nuevo ejercicio")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Guardar", action: save)
                    .disabled(trimmedName.isEmpty)
            }
        }
    }

    private func save() {
        // Si ya existe uno con ese nombre, no lo duplicamos: simplemente lo usamos.
        let alreadyExists = exercises.contains { WorkoutService.namesMatch($0.name, trimmedName) }
        if !alreadyExists {
            context.insert(Exercise(name: trimmedName, muscleGroup: muscleGroup, isCustom: true))
            WorkoutService.save(context)
        }
        onCreate(trimmedName)
    }
}
