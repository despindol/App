import Foundation

/// Funciones de formato para mostrar números, fechas y duraciones.
enum Formatters {
    /// Fechas siempre en español, independientemente del idioma del sistema.
    static let spanish = Locale(identifier: "es")

    /// "82,5" / "80". Sin separador de miles para que se pueda editar fácilmente.
    static func weight(_ value: Double) -> String {
        value.formatted(.number.precision(.fractionLength(0...2)).grouping(.never))
    }

    /// "80 kg × 8"
    static func set(weight: Double, reps: Int) -> String {
        "\(self.weight(weight)) kg × \(reps)"
    }

    /// "12.340 kg"
    static func volume(_ value: Double) -> String {
        "\(value.formatted(.number.precision(.fractionLength(0)))) kg"
    }

    /// "1 h 05 min" / "45 min"
    static func duration(_ interval: TimeInterval) -> String {
        let totalMinutes = max(0, Int(interval / 60))
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return String(format: "%d h %02d min", hours, minutes)
        }
        return "\(minutes) min"
    }

    /// Formato de reloj: "1:05:09" o "4:09".
    static func clock(_ interval: TimeInterval) -> String {
        let totalSeconds = max(0, Int(interval))
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%d:%02d", minutes, seconds)
    }

    /// "Lunes, 14 de diciembre"
    static func longDate(_ date: Date) -> String {
        let text = date.formatted(.dateTime.weekday(.wide).day().month(.wide).locale(spanish))
        return text.prefix(1).uppercased() + text.dropFirst()
    }

    /// "14 dic 2026"
    static func shortDate(_ date: Date) -> String {
        date.formatted(.dateTime.day().month(.abbreviated).year().locale(spanish))
    }

    /// "18:30"
    static func time(_ date: Date) -> String {
        date.formatted(.dateTime.hour().minute().locale(spanish))
    }

    /// Convierte el texto de un campo numérico en número. Acepta coma o punto decimal.
    static func parseNumber(_ text: String) -> Double? {
        let normalized = text
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: ",", with: ".")
        guard let value = Double(normalized), value.isFinite else { return nil }
        return value
    }
}
