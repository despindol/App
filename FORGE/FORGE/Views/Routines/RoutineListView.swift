import SwiftUI
import SwiftData

/// Lista de rutinas: crear, editar, eliminar e iniciar.
struct RoutineListView: View {
    @Environment(\.modelContext) private var context
    @Environment(WorkoutPresenter.self) private var presenter
    @Query(sort: \Routine.sortIndex) private var routines: [Routine]

    /// Rutina recién creada, para abrir su editor automáticamente.
    @State private var newRoutine: Routine?

    var body: some View {
        NavigationStack {
            Group {
                if routines.isEmpty {
                    ContentUnavailableView(
                        "Sin rutinas",
                        systemImage: "list.bullet.rectangle",
                        description: Text("Crea una rutina con el botón +.")
                    )
                } else {
                    List {
                        ForEach(routines) { routine in
                            NavigationLink {
                                RoutineEditorView(routine: routine)
                            } label: {
                                RoutineRow(routine: routine)
                            }
                            .listRowBackground(Theme.card)
                            .swipeActions(edge: .leading) {
                                Button {
                                    presenter.startWorkout(from: routine, context: context)
                                } label: {
                                    Label("Iniciar", systemImage: "play.fill")
                                }
                                .tint(Theme.accent)
                            }
                        }
                        .onDelete(perform: deleteRoutines)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Theme.background)
            .navigationTitle("Rutinas")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: createRoutine) {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Nueva rutina")
                }
            }
            .navigationDestination(item: $newRoutine) { routine in
                RoutineEditorView(routine: routine)
            }
        }
    }

    private func createRoutine() {
        let nextIndex = (routines.map(\.sortIndex).max() ?? -1) + 1
        let routine = Routine(name: "Nueva rutina", sortIndex: nextIndex)
        context.insert(routine)
        WorkoutService.save(context)
        newRoutine = routine
    }

    private func deleteRoutines(at offsets: IndexSet) {
        for index in offsets {
            context.delete(routines[index])
        }
        WorkoutService.save(context)
    }
}

/// Fila de la lista de rutinas.
private struct RoutineRow: View {
    let routine: Routine

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(routine.name)
                .font(.headline)
            HStack(spacing: 6) {
                if let weekday = routine.weekday {
                    Text(DateHelpers.weekdayName(weekday))
                        .foregroundStyle(Theme.accent)
                    Text("·")
                }
                Text("\(routine.exercises.count) ejercicios")
            }
            .font(.subheadline)
            .foregroundStyle(Theme.secondaryText)
        }
        .padding(.vertical, 6)
    }
}
