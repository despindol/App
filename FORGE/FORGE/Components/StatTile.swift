import SwiftUI

/// Un dato numérico con su etiqueta, p. ej. "3 · Entrenamientos".
struct StatTile: View {
    let title: String
    let value: String
    let systemImage: String

    var body: some View {
        Card {
            Label(title, systemImage: systemImage)
                .font(.caption)
                .foregroundStyle(Theme.secondaryText)
            Text(value)
                .font(.title2.bold().monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
    }
}
