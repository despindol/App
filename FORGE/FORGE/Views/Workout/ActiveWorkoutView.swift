import SwiftUI
import SwiftData

/// Registro del entrenamiento en curso.
///
/// Cada cambio se guarda en SwiftData en el momento, así que si la app se cierra
/// el entrenamiento sigue ahí al volver a abrirla.
struct ActiveWorkoutView: View {
    @Bindable var session: WorkoutSession

    @Environment(\.modelContext) private var context
    @Environment(WorkoutPresenter.self) private var presenter

    @State private var restTimer = RestTimer()
    /// Última marca de cada ejercicio, por nombre. Se calcula al abrir y al añadir ejercicios.
    @State private var lastPerformances: [String: LastPerformance] = [:]

    @State private var showingExercisePicker = false
    @State private var showingFinishDialog = false
    @State private var showingEmptyFinishAlert = false
    @State private var showingDiscardDialog = false

    var body: some View {
        NavigationStack {
            List {
                summarySection

                ForEach(session.sortedExercises) { exercise in
                    exerciseSection(exercise)
                }

                Section {
                    Button {
                        showingExercisePicker = true
                    } label: {
                        Label("Agregar ejercicio", systemImage: "plus")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    Button(role: .destructive) {
                        showingDiscardDialog = true
                    } label: {
                        Text("Descartar entrenamiento")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                }
                .listRowBackground(Theme.card)
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .scrollDismissesKeyboard(.interactively)
            .safeAreaInset(edge: .bottom) {
                if restTimer.isRunning {
                    RestTimerView(timer: restTimer)
                }
            }
            .navigationTitle(session.routineName)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .sheet(isPresented: $showingExercisePicker) {
                ExercisePickerView { name in
                    WorkoutService.addExercise(named: name, to: session, context: context)
                    loadLastPerformances()
                }
            }
            .confirmationDialog("¿Finalizar entrenamiento?", isPresented: $showingFinishDialog, titleVisibility: .visible) {
                Button("Finalizar y guardar", action: finishWorkout)
                Button("Seguir entrenando", role: .cancel) {}
            } message: {
                Text("Las series que no hayas marcado como completadas no se guardarán.")
            }
            .alert("No has completado ninguna serie", isPresented: $showingEmptyFinishAlert) {
                Button("Descartar entrenamiento", role: .destructive, action: discardWorkout)
                Button("Seguir entrenando", role: .cancel) {}
            } message: {
                Text("Marca al menos una serie con ✓ para guardar el entrenamiento.")
            }
            .confirmationDialog("¿Descartar entrenamiento?", isPresented: $showingDiscardDialog, titleVisibility: .visible) {
                Button("Descartar", role: .destructive, action: discardWorkout)
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Se borrará todo lo registrado en esta sesión.")
            }
            .onAppear(perform: loadLastPerformances)
        }
    }

    // MARK: - Secciones

    private var summarySection: some View {
        Section {
            HStack {
                summaryItem(title: "Duración") {
                    TimelineView(.periodic(from: .now, by: 1)) { context in
                        Text(Formatters.clock(context.date.timeIntervalSince(session.startDate)))
                    }
                }
                summaryItem(title: "Series") {
                    Text("\(session.completedSetCount)")
                }
                summaryItem(title: "Volumen") {
                    Text(Formatters.volume(session.totalVolume))
                }
            }
            .padding(.vertical, 4)
        }
        .listRowBackground(Theme.card)
    }

    private func summaryItem<Value: View>(title: String, @ViewBuilder value: () -> Value) -> some View {
        VStack(spacing: 2) {
            Text(title)
                .font(.caption)
                .foregroundStyle(Theme.secondaryText)
            value()
                .font(.headline.monospacedDigit())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity)
    }

    private func exerciseSection(_ exercise: SessionExercise) -> some View {
        Section {
            SetColumnsHeader()
                .listRowBackground(Theme.card)

            ForEach(Array(exercise.sortedSets.enumerated()), id: \.element.id) { index, set in
                SetRowView(set: set, number: index + 1) { isCompleted in
                    if isCompleted {
                        restTimer.start()
                    }
                    WorkoutService.save(context)
                }
                .swipeActions(edge: .trailing, allowsFullSwipe: true) {
                    Button(role: .destructive) {
                        WorkoutService.deleteSet(set, from: exercise, context: context)
                    } label: {
                        Label("Eliminar", systemImage: "trash")
                    }
                }
            }

            Button {
                WorkoutService.addSet(to: exercise, context: context)
            } label: {
                Label("Agregar serie", systemImage: "plus")
                    .frame(maxWidth: .infinity, minHeight: 36)
            }
            .listRowBackground(Theme.card)
        } header: {
            exerciseHeader(exercise)
        }
    }

    private func exerciseHeader(_ exercise: SessionExercise) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(exercise.name)
                    .font(.title3.bold())
                    .foregroundStyle(.white)
                Text(lastPerformanceText(for: exercise.name))
                    .font(.footnote)
                    .foregroundStyle(Theme.secondaryText)
            }
            Spacer()
            Menu {
                Button(role: .destructive) {
                    WorkoutService.removeExercise(exercise, from: session, context: context)
                } label: {
                    Label("Eliminar ejercicio", systemImage: "trash")
                }
            } label: {
                Image(systemName: "ellipsis.circle")
                    .font(.title3)
                    .frame(width: 44, height: 44)
            }
        }
        .textCase(nil)
        .padding(.top, 8)
    }

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                presenter.minimize()
            } label: {
                Image(systemName: "chevron.down")
            }
            .accessibilityLabel("Minimizar")
        }
        ToolbarItem(placement: .topBarTrailing) {
            Button("Finalizar") {
                if session.completedSetCount == 0 {
                    showingEmptyFinishAlert = true
                } else {
                    showingFinishDialog = true
                }
            }
            .fontWeight(.bold)
        }
        ToolbarItemGroup(placement: .keyboard) {
            Spacer()
            Button("Listo") { dismissKeyboard() }
        }
    }

    // MARK: - Acciones

    private func lastPerformanceText(for name: String) -> String {
        guard let last = lastPerformances[name] else { return "Sin registros anteriores" }
        return "Anterior: \(Formatters.set(weight: last.weight, reps: last.reps)) · \(Formatters.shortDate(last.date))"
    }

    private func loadLastPerformances() {
        var result: [String: LastPerformance] = [:]
        for exercise in session.exercises {
            result[exercise.name] = WorkoutService.lastPerformance(of: exercise.name, context: context)
        }
        lastPerformances = result
    }

    private func finishWorkout() {
        restTimer.stop()
        presenter.finishActiveSession()
    }

    private func discardWorkout() {
        restTimer.stop()
        presenter.discardActiveSession()
    }
}
