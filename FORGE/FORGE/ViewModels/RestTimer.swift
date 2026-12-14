import Foundation
import Observation

/// Cronómetro de descanso entre series.
///
/// Guarda la hora de fin en lugar de restar segundos, así sigue siendo exacto
/// aunque la pantalla se bloquee o la app pase a segundo plano.
@Observable
final class RestTimer {
    private static let durationKey = "restDurationSeconds"

    private(set) var endDate: Date? = nil
    /// Duración del descanso. Se recuerda el último valor que elegiste con −15 / +15.
    private(set) var duration: TimeInterval

    init() {
        let saved = UserDefaults.standard.double(forKey: Self.durationKey)
        duration = saved > 0 ? saved : 90
    }

    var isRunning: Bool { endDate != nil }

    func start() {
        endDate = Date().addingTimeInterval(duration)
    }

    /// Ajusta el descanso en curso y la duración por defecto de los siguientes.
    func adjust(by seconds: TimeInterval) {
        duration = max(15, duration + seconds)
        UserDefaults.standard.set(duration, forKey: Self.durationKey)
        if let endDate {
            self.endDate = endDate.addingTimeInterval(seconds)
        }
    }

    func stop() {
        endDate = nil
    }

    func remaining(at date: Date) -> TimeInterval {
        guard let endDate else { return 0 }
        return max(0, endDate.timeIntervalSince(date))
    }
}
