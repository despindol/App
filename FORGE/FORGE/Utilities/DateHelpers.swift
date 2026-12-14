import Foundation

/// Utilidades de calendario. La semana empieza en lunes.
enum DateHelpers {
    static var calendar: Calendar {
        var calendar = Calendar.current
        calendar.firstWeekday = 2 // lunes
        return calendar
    }

    static func startOfWeek(for date: Date) -> Date {
        calendar.dateInterval(of: .weekOfYear, for: date)?.start ?? calendar.startOfDay(for: date)
    }

    /// Día de la semana de una fecha (1 = domingo … 7 = sábado).
    static func weekday(of date: Date) -> Int {
        calendar.component(.weekday, from: date)
    }

    /// Días de la semana en el orden en que se muestran (lunes primero).
    static let weekdaysMondayFirst = [2, 3, 4, 5, 6, 7, 1]

    static func weekdayName(_ weekday: Int) -> String {
        let names = ["Domingo", "Lunes", "Martes", "Miércoles", "Jueves", "Viernes", "Sábado"]
        guard (1...7).contains(weekday) else { return "" }
        return names[weekday - 1]
    }
}
