# FORGE — Ideas y plan

Lista de ideas de Diego (15 dic 2026), ordenadas por dificultad.
Regla: antes de empezar una idea nueva, la anterior tiene que estar terminada **y usándose en el gym**.

## Nivel 1 — Lo haces tú, guiado (cambiar valores, sin lógica nueva)

| Idea | Dónde está | Nota |
|---|---|---|
| Cambiar el color de acento | `Utilities/Theme.swift` → `accent` | Un color fijo en el código. Elegirlo desde la app es Nivel 2. |
| Logo / ícono de la app | `Assets` → `AppIcon` | Arrastra un PNG de 1024×1024. |
| Duración por defecto del descanso | `ViewModels/RestTimer.swift` → `90` | Ya existe −15/+15, que se recuerda. |

## Nivel 2 — Funciones pequeñas (un campo nuevo o una pantalla)

| Idea | Valor | Nota |
|---|---|---|
| **Aviso del timer con la pantalla bloqueada** | ⭐⭐⭐ | Notificación local con sonido. Sin esto, el timer casi no sirve con el teléfono en la bolsa. No puede ser una alarma que suene sin límite (Apple lo restringe). |
| **Sensación por serie** (😎 sobrado / 🙂 fresco / 😤 vamos / 🥵 bájale) | ⭐⭐⭐ | "Reconocimiento por serie" y "caritas de cansancio" son la misma idea, así que van juntas. Además alimenta las sugerencias de peso. |
| Tipo de serie: calentamiento / drop set | ⭐⭐ | Un campo por serie. El calentamiento no cuenta para récords ni volumen. |
| Pantalla de Ajustes (timer, kg/lb, color) | ⭐⭐ | Junta tres ideas en una pantalla. |
| Resumen al terminar (récords, mejor peso, mejora vs. la vez anterior) | ⭐⭐ | Los datos ya existen. |
| Sugerencia de descanso por ejercicio | ⭐ | Regla simple: compuesto 2–3 min, aislado 60–90 s. |

## Nivel 3 — Funciones medianas (modelos nuevos, varias pantallas)

| Idea | Nota |
|---|---|
| **Sugerencias de peso** (ya definidas) | Rango de repeticiones, +5 kg en pierna, bajar tras 2 registros malos. Ver memoria del proyecto. |
| kg / lb | Guardar siempre en kg y convertir al mostrar. Toca muchas pantallas. |
| Peso corporal (dominadas, fondos, asistidos) | Peso corporal en Ajustes y ejercicios marcados como "peso corporal"; el campo de peso sería lastre (+) o asistencia (−). |
| Racha semanal con objetivo ("mínimo 4 días") | Motivador y barato de construir. |
| Objetivos acumulados ("levantar un edificio") | Barra de progreso sumando volumen. Se puede unir con la racha. |
| **Timer de box** | Rondas, descanso, vibración y sonido fuertes, frases aleatorias leídas en voz alta, pantalla siempre encendida. Módulo independiente: buen proyecto para aprender. |
| Otros deportes (correr, nadar: distancia + tiempo) | Registro manual. Importar de Apple Salud es Nivel 4. |
| Compartir una rutina como archivo (AirDrop) | Versión simple del "modo coach". |

## Nivel 4–5 — Avanzado / pensarlo dos veces

| Idea | Por qué esperar |
|---|---|
| Conexión con Claude | Requiere internet, una API key y pagar por uso. Primero hay que definir para qué exactamente; las reglas simples resuelven casi todo. |
| Modo coach real / función de pago | Requiere servidor o CloudKit, cuentas, App Store (99 USD/año) y cobros. Es otro producto. |
| Logros tipo videojuego | Se solapa con racha, objetivos y resumen. Primero esos. |
| Seguimiento de agua | ¿Lo usarías de verdad en medio de una serie? Candidato a eliminar. |

## Orden recomendado

Prioridad = fricciones reales que Diego vivió entrenando (15 dic 2026):

1. **Configurar el timer** — Nivel 1 (duración por defecto en código). Nota: la barra del timer ya tiene −15/+15 y recuerda el valor.
2. **Timer con pantalla bloqueada** — Nivel 2 (notificación local).
3. **Series de calentamiento** — Nivel 2 (tipo de serie; no cuentan para récords ni volumen).
4. **Dominadas / asistidos** — Nivel 3 (falta decidir cómo registrarlas).
5. Después: sensación por serie → sugerencias de peso.
6. Lo demás espera hasta que vuelva a ser una fricción real.
