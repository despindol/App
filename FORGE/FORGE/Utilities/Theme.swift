import SwiftUI

/// Colores y medidas compartidas por toda la app.
enum Theme {
    /// Verde eléctrico, usado con moderación para acciones principales y estados completados.
    static let accent = Color(red: 0.20, green: 0.95, blue: 0.55)
    static let background = Color.black
    static let card = Color(white: 0.11)
    static let cardElevated = Color(white: 0.17)
    static let secondaryText = Color(white: 0.62)
    static let cornerRadius: CGFloat = 16
}
