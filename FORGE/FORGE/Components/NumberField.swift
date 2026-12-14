import SwiftUI

/// Campo numérico para peso o repeticiones.
///
/// Edita un texto interno y actualiza el valor en cada pulsación, así el dato
/// queda guardado aunque marques la serie sin cerrar el teclado.
/// Un valor 0 se muestra vacío (con el placeholder) para escribir directamente.
struct NumberField: View {
    let placeholder: String
    @Binding var value: Double
    var allowsDecimals = true

    @State private var text = ""
    @FocusState private var isFocused: Bool

    var body: some View {
        TextField(placeholder, text: $text)
            .keyboardType(allowsDecimals ? .decimalPad : .numberPad)
            .multilineTextAlignment(.center)
            .font(.title3.weight(.semibold).monospacedDigit())
            .padding(.vertical, 10)
            .background(Theme.cardElevated, in: RoundedRectangle(cornerRadius: 10))
            .focused($isFocused)
            .onAppear { text = displayText(for: value) }
            .onChange(of: text) { _, newText in
                if newText.isEmpty {
                    value = 0
                } else if let parsed = Formatters.parseNumber(newText) {
                    // Límite razonable para evitar valores absurdos por un error de tecleo.
                    value = min(max(parsed, 0), 9999)
                }
            }
            .onChange(of: isFocused) { _, focused in
                // Al salir del campo, normalizamos el texto (p. ej. "80," → "80").
                if !focused { text = displayText(for: value) }
            }
    }

    private func displayText(for value: Double) -> String {
        value == 0 ? "" : Formatters.weight(value)
    }
}
