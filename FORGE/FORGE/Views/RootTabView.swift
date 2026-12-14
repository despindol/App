import SwiftUI
import SwiftData

/// Navegación principal con las cuatro pestañas.
/// También presenta la pantalla de entrenamiento, que puede abrirse desde cualquier pestaña.
struct RootTabView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.scenePhase) private var scenePhase
    @State private var presenter = WorkoutPresenter()

    var body: some View {
        TabView {
            HomeView()
                .tabItem { Label("Inicio", systemImage: "house.fill") }
            RoutineListView()
                .tabItem { Label("Rutinas", systemImage: "list.bullet.rectangle") }
            HistoryListView()
                .tabItem { Label("Historial", systemImage: "clock.arrow.circlepath") }
            ProgressTabView()
                .tabItem { Label("Progreso", systemImage: "chart.line.uptrend.xyaxis") }
        }
        .environment(presenter)
        .fullScreenCover(isPresented: $presenter.isPresented, onDismiss: {
            presenter.performPendingAction(context: context)
        }) {
            if let session = presenter.activeSession {
                ActiveWorkoutView(session: session)
                    .environment(presenter)
            }
        }
        .alert("Ya tienes un entrenamiento en curso", isPresented: $presenter.showsAlreadyActiveAlert) {
            Button("Continuar entrenamiento") { presenter.resume() }
            Button("Cancelar", role: .cancel) {}
        } message: {
            Text("Termínalo o descártalo antes de empezar otro.")
        }
        .task {
            SeedDataService.seedIfNeeded(context: context)
            presenter.restoreUnfinishedSession(context: context)
        }
        .onChange(of: scenePhase) { _, phase in
            // Guardado extra al salir de la app, para no perder nada.
            if phase != .active {
                WorkoutService.save(context)
            }
        }
    }
}
