import SwiftUI
import SwiftData

/// Entrenamientos terminados, del más reciente al más antiguo.
struct HistoryListView: View {
    @Environment(\.modelContext) private var context
    @Query(
        filter: #Predicate<WorkoutSession> { $0.endDate != nil },
        sort: \WorkoutSession.startDate,
        order: .reverse
    ) private var sessions: [WorkoutSession]

    var body: some View {
        NavigationStack {
            Group {
                if sessions.isEmpty {
                    ContentUnavailableView(
                        "Sin entrenamientos",
                        systemImage: "clock.arrow.circlepath",
                        description: Text("Los entrenamientos que finalices aparecerán aquí.")
                    )
                } else {
                    List {
                        ForEach(sessions) { session in
                            NavigationLink {
                                SessionDetailView(session: session)
                            } label: {
                                HistoryRow(session: session)
                            }
                            .listRowBackground(Theme.card)
                        }
                        .onDelete(perform: deleteSessions)
                    }
                    .scrollContentBackground(.hidden)
                }
            }
            .background(Theme.background)
            .navigationTitle("Historial")
        }
    }

    private func deleteSessions(at offsets: IndexSet) {
        for index in offsets {
            context.delete(sessions[index])
        }
        WorkoutService.save(context)
    }
}

private struct HistoryRow: View {
    let session: WorkoutSession

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(session.routineName)
                    .font(.headline)
                Spacer()
                Text(Formatters.shortDate(session.startDate))
                    .font(.subheadline)
                    .foregroundStyle(Theme.secondaryText)
            }
            HStack(spacing: 16) {
                Label(Formatters.duration(session.duration), systemImage: "timer")
                Label(Formatters.volume(session.totalVolume), systemImage: "scalemass")
                Label("\(session.completedSetCount)", systemImage: "checkmark.circle")
            }
            .font(.footnote.monospacedDigit())
            .foregroundStyle(Theme.secondaryText)
        }
        .padding(.vertical, 6)
    }
}
