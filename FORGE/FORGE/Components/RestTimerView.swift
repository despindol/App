import SwiftUI

/// Barra del cronómetro de descanso. Aparece al completar una serie.
struct RestTimerView: View {
    let timer: RestTimer

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.5)) { context in
            let remaining = timer.remaining(at: context.date)
            let isDone = remaining <= 0

            HStack(spacing: 12) {
                adjustButton("−15", seconds: -15)

                VStack(spacing: 2) {
                    Text(isDone ? "Descanso terminado" : "Descanso")
                        .font(.caption)
                        .foregroundStyle(Theme.secondaryText)
                    Text(Formatters.clock(remaining.rounded(.up)))
                        .font(.title.bold().monospacedDigit())
                        .foregroundStyle(isDone ? Theme.accent : .white)
                }
                .frame(maxWidth: .infinity)

                adjustButton("+15", seconds: 15)

                Button {
                    timer.stop()
                } label: {
                    Text(isDone ? "Cerrar" : "Saltar")
                        .font(.subheadline.weight(.semibold))
                        .frame(minWidth: 64, minHeight: 44)
                }
                .buttonStyle(.bordered)
            }
            // Vibración cuando termina el descanso.
            .sensoryFeedback(.success, trigger: isDone) { _, newValue in newValue }
        }
        .padding(12)
        .background(Theme.cardElevated, in: RoundedRectangle(cornerRadius: Theme.cornerRadius))
        .padding(.horizontal)
        .padding(.bottom, 8)
    }

    private func adjustButton(_ title: String, seconds: TimeInterval) -> some View {
        Button {
            timer.adjust(by: seconds)
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold).monospacedDigit())
                .frame(minWidth: 44, minHeight: 44)
        }
        .buttonStyle(.bordered)
    }
}
