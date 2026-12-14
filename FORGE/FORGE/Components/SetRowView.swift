import SwiftUI

/// Fila de una serie durante el entrenamiento: número, peso, repeticiones y botón ✓.
struct SetRowView: View {
    @Bindable var set: ExerciseSet
    let number: Int
    /// Se llama al marcar o desmarcar la serie, con el nuevo estado.
    let onToggleCompleted: (Bool) -> Void

    var body: some View {
        HStack(spacing: 10) {
            Text("\(number)")
                .font(.headline.monospacedDigit())
                .foregroundStyle(Theme.secondaryText)
                .frame(width: 28)

            NumberField(placeholder: "kg", value: $set.weight)
            NumberField(placeholder: "reps", value: repsBinding, allowsDecimals: false)

            Button {
                set.isCompleted.toggle()
                onToggleCompleted(set.isCompleted)
            } label: {
                Image(systemName: set.isCompleted ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 32))
                    .foregroundStyle(set.isCompleted ? Theme.accent : Theme.secondaryText)
                    .frame(width: 48, height: 48)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(set.isCompleted ? "Marcar como pendiente" : "Marcar como completada")
        }
        .listRowBackground(set.isCompleted ? Theme.accent.opacity(0.14) : Theme.card)
    }

    /// `NumberField` trabaja con Double; las repeticiones son Int.
    private var repsBinding: Binding<Double> {
        Binding(
            get: { Double(set.reps) },
            set: { set.reps = Int(min(max($0, 0), 999)) }
        )
    }
}

/// Cabecera de columnas para las filas de series.
struct SetColumnsHeader: View {
    var body: some View {
        HStack(spacing: 10) {
            Text("SERIE").frame(width: 28)
            Text("KG").frame(maxWidth: .infinity)
            Text("REPS").frame(maxWidth: .infinity)
            Image(systemName: "checkmark").frame(width: 48)
        }
        .font(.caption2.weight(.semibold))
        .foregroundStyle(Theme.secondaryText)
    }
}
