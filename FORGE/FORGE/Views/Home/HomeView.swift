import SwiftUI
import SwiftData

/// Pantalla de inicio: hoy, la semana y el último entrenamiento.
struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Environment(WorkoutPresenter.self) private var presenter

    @Query(sort: \Routine.sortIndex) private var routines: [Routine]
    @Query(
        filter: #Predicate<WorkoutSession> { $0.endDate != nil },
        sort: \WorkoutSession.startDate,
        order: .reverse
    ) private var finishedSessions: [WorkoutSession]

    @State private var showingRoutinePicker = false
    /// Rutina elegida en la hoja; se inicia al cerrarse la hoja para no solapar pantallas.
    @State private var pendingRoutine: Routine?

    private var todaysRoutine: Routine? {
        let today = DateHelpers.weekday(of: .now)
        return routines.first { $0.weekday == today }
    }

    private var thisWeekSessions: [WorkoutSession] {
        let weekStart = DateHelpers.startOfWeek(for: .now)
        return finishedSessions.filter { $0.startDate >= weekStart }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(Formatters.longDate(.now))
                        .font(.subheadline)
                        .foregroundStyle(Theme.secondaryText)

                    if let active = presenter.activeSession {
                        activeWorkoutCard(active)
                    }

                    todayCard

                    HStack(spacing: 12) {
                        StatTile(title: "Esta semana", value: "\(thisWeekSessions.count)", systemImage: "flame")
                        StatTile(
                            title: "Tiempo",
                            value: Formatters.duration(thisWeekSessions.reduce(0) { $0 + $1.duration }),
                            systemImage: "timer"
                        )
                    }

                    lastWorkoutSection
                }
                .padding()
            }
            .background(Theme.background)
            .navigationTitle("FORGE")
            .sheet(isPresented: $showingRoutinePicker, onDismiss: startPendingRoutine) {
                RoutinePickerSheet { routine in
                    pendingRoutine = routine
                }
            }
        }
    }

    // MARK: - Secciones

    private func activeWorkoutCard(_ session: WorkoutSession) -> some View {
        Card {
            Label("Entrenamiento en curso", systemImage: "bolt.fill")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.accent)
            Text(session.routineName)
                .font(.title3.bold())
            TimelineView(.periodic(from: .now, by: 1)) { context in
                Text(Formatters.clock(context.date.timeIntervalSince(session.startDate)))
                    .font(.subheadline.monospacedDigit())
                    .foregroundStyle(Theme.secondaryText)
            }
            Button("Continuar") { presenter.resume() }
                .buttonStyle(.primary)
        }
    }

    private var todayCard: some View {
        Card {
            Text("HOY")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Theme.secondaryText)

            if let routine = todaysRoutine {
                Text(routine.name)
                    .font(.title2.bold())
                Text("\(routine.exercises.count) ejercicios")
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
                Button {
                    presenter.startWorkout(from: routine, context: context)
                } label: {
                    Label("Iniciar entrenamiento", systemImage: "play.fill")
                }
                .buttonStyle(.primary)
                Button("Elegir otra rutina") { showingRoutinePicker = true }
                    .frame(maxWidth: .infinity, minHeight: 44)
            } else {
                Text("Sin entrenamiento programado")
                    .font(.title3.bold())
                Button {
                    showingRoutinePicker = true
                } label: {
                    Label("Iniciar entrenamiento", systemImage: "play.fill")
                }
                .buttonStyle(.primary)
                .disabled(routines.isEmpty)
            }
        }
    }

    @ViewBuilder
    private var lastWorkoutSection: some View {
        Text("Último entrenamiento")
            .font(.headline)
            .padding(.top, 8)

        if let last = finishedSessions.first {
            NavigationLink {
                SessionDetailView(session: last)
            } label: {
                Card {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(last.routineName)
                                .font(.headline)
                            Text(Formatters.shortDate(last.startDate))
                                .font(.subheadline)
                                .foregroundStyle(Theme.secondaryText)
                        }
                        Spacer()
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(Formatters.duration(last.duration))
                            Text(Formatters.volume(last.totalVolume))
                                .foregroundStyle(Theme.secondaryText)
                        }
                        .font(.subheadline.monospacedDigit())
                        Image(systemName: "chevron.right")
                            .foregroundStyle(Theme.secondaryText)
                    }
                }
            }
            .buttonStyle(.plain)
        } else {
            Card {
                Text("Aún no has registrado ningún entrenamiento.")
                    .foregroundStyle(Theme.secondaryText)
            }
        }
    }

    private func startPendingRoutine() {
        guard let routine = pendingRoutine else { return }
        pendingRoutine = nil
        presenter.startWorkout(from: routine, context: context)
    }
}
