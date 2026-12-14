import SwiftUI
import SwiftData

@main
struct FORGEApp: App {
    var body: some Scene {
        WindowGroup {
            RootTabView()
                .preferredColorScheme(.dark)
                .tint(Theme.accent)
        }
        // Base de datos local (SwiftData). Todo se guarda en el iPhone.
        .modelContainer(for: [
            Exercise.self,
            Routine.self,
            RoutineExercise.self,
            WorkoutSession.self,
            SessionExercise.self,
            ExerciseSet.self,
        ])
    }
}
