import Foundation
import Observation
import SwiftData

/// Estado compartido del entrenamiento en curso.
///
/// Vive en la raíz de la app para que el entrenamiento se pueda abrir desde
/// Inicio o Rutinas, minimizarse y retomarse, y recuperarse al reabrir la app.
@MainActor
@Observable
final class WorkoutPresenter {
    private(set) var activeSession: WorkoutSession? = nil
    /// Controla si la pantalla de entrenamiento está visible.
    var isPresented = false
    /// Se activa si intentas empezar otro entrenamiento teniendo uno en curso.
    var showsAlreadyActiveAlert = false
    /// Acción que se ejecutará cuando la pantalla de entrenamiento termine de cerrarse.
    /// Así ninguna vista sigue mostrando datos que se van a borrar.
    private var pendingAction: PendingAction? = nil

    private enum PendingAction {
        case finish(WorkoutSession)
        case discard(WorkoutSession)
    }

    /// Busca un entrenamiento sin terminar (p. ej. si la app se cerró a mitad) y lo reabre.
    func restoreUnfinishedSession(context: ModelContext) {
        guard activeSession == nil else { return }
        let descriptor = FetchDescriptor<WorkoutSession>(
            predicate: #Predicate { $0.endDate == nil },
            sortBy: [SortDescriptor(\.startDate, order: .reverse)]
        )
        if let unfinished = try? context.fetch(descriptor).first {
            activeSession = unfinished
            isPresented = true
        }
    }

    func startWorkout(from routine: Routine, context: ModelContext) {
        guard activeSession == nil else {
            showsAlreadyActiveAlert = true
            return
        }
        activeSession = WorkoutService.startSession(from: routine, context: context)
        isPresented = true
    }

    func resume() {
        isPresented = activeSession != nil
    }

    /// Oculta el entrenamiento sin terminarlo.
    func minimize() {
        isPresented = false
    }

    func finishActiveSession() {
        if let session = activeSession {
            pendingAction = .finish(session)
        }
        close()
    }

    func discardActiveSession() {
        if let session = activeSession {
            pendingAction = .discard(session)
        }
        close()
    }

    /// Se llama cuando la pantalla de entrenamiento ya se ha cerrado.
    func performPendingAction(context: ModelContext) {
        guard let action = pendingAction else { return }
        pendingAction = nil
        switch action {
        case .finish(let session):
            WorkoutService.finish(session, context: context)
        case .discard(let session):
            WorkoutService.discard(session, context: context)
        }
    }

    private func close() {
        isPresented = false
        activeSession = nil
    }
}
