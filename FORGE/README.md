# FORGE — tracker personal de gimnasio (iOS)

App nativa en Swift + SwiftUI + SwiftData. Sin backend ni cuentas: todo se guarda en el iPhone.

## Requisitos

- Xcode 16 o superior (el proyecto usa carpetas sincronizadas).
- iOS 17 o superior.

## Cómo abrirla

1. Abre `FORGE/FORGE.xcodeproj` en Xcode.
2. Selecciona el target **FORGE** → *Signing & Capabilities* → elige tu *Team* (tu Apple ID personal sirve).
3. Elige un simulador o tu iPhone y pulsa ▶︎ (`Cmd + R`).

Cualquier archivo `.swift` que añadas dentro de `FORGE/FORGE/` entra en el proyecto automáticamente.

## Estructura

```
FORGE/FORGE/
├── App/            Punto de entrada (FORGEApp) y contenedor de SwiftData
├── Models/         Exercise, Routine, RoutineExercise, WorkoutSession, SessionExercise, ExerciseSet
├── Services/       WorkoutService (lógica del entrenamiento), StatsService (estadísticas), SeedDataService (datos iniciales)
├── ViewModels/     WorkoutPresenter (entrenamiento activo), RestTimer (descanso)
├── Views/          Una carpeta por pestaña + Workout (registro)
├── Components/     Piezas reutilizables: Card, StatTile, NumberField, SetRowView, RestTimerView…
└── Utilities/      Theme, Formatters, DateHelpers, Keyboard
```

Orden recomendado para leer el código: `Models` → `Services/WorkoutService` → `ViewModels/WorkoutPresenter` → `Views/Workout/ActiveWorkoutView`.

## Decisiones de diseño

- **Rutinas = plantillas; entrenamientos = copias.** Al iniciar una rutina se copian sus ejercicios a un `WorkoutSession`. Editar o borrar una rutina nunca cambia el historial.
- **Los ejercicios se identifican por nombre** (sin distinguir mayúsculas). Si renombras un ejercicio, su historial anterior queda con el nombre viejo.
- **Peso prellenado:** cada serie empieza con el último peso que levantaste en ese ejercicio (o el peso inicial de la rutina si no hay registros) y las repeticiones objetivo.
- **Nada se pierde:** cada cambio se guarda al momento. Si cierras la app a mitad de entrenamiento, al abrirla vuelve a aparecer.
- **Al finalizar**, las series sin marcar con ✓ se descartan.
- **Descanso:** empieza solo al marcar una serie. Por defecto 90 s; −15 / +15 ajustan el actual y se recuerdan para los siguientes.
- **Entrenamiento del día:** cada rutina puede tener un día de la semana. Las 5 rutinas iniciales vienen de lunes a viernes; cámbialo en el editor de cada rutina.
- Unidades en kg. Semana de lunes a domingo.
