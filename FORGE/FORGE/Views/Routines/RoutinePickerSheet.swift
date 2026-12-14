import SwiftUI
import SwiftData

/// Hoja para elegir qué rutina iniciar.
struct RoutinePickerSheet: View {
    let onSelect: (Routine) -> Void

    @Environment(\.dismiss) private var dismiss
    @Query(sort: \Routine.sortIndex) private var routines: [Routine]

    var body: some View {
        NavigationStack {
            List(routines) { routine in
                Button {
                    onSelect(routine)
                    dismiss()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(routine.name)
                                .font(.headline)
                            Text("\(routine.exercises.count) ejercicios")
                                .font(.subheadline)
                                .foregroundStyle(Theme.secondaryText)
                        }
                        Spacer()
                        Image(systemName: "play.circle.fill")
                            .font(.title)
                            .foregroundStyle(Theme.accent)
                    }
                    .padding(.vertical, 6)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .disabled(routine.exercises.isEmpty)
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Elegir rutina")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { dismiss() }
                }
            }
        }
    }
}
