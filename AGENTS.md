# Basket Multi — parámetros de trabajo

Godot · Jolt Physics. Plan y agenda: Obsidian `GameDev-Plan/02a Plan Basket AGDG MVP.md`.

## Ley
- Una tarea por sesión: solo la tarea acordada (la de `NEXT_TASKS.md` o la agenda del vault).
  Lo que esté fuera de tarea se anota en `NEXT_TASKS.md` y se avisa, no se arregla.

## Capas (dónde vive cada cosa)
- **Vault = GRAN escala.** `Documents\Obsidian Vault\GameDev-Plan\` — épicas, roadmap,
  gates, agenda semanal. Lo escribe y actualiza SOLO el user. Los agentes lo leen como
  contexto, nunca escriben tareas ahí. Ej: "gameplay 2vs2" es una épica del vault.
- **Este repo = arquitectura + MICRO escala.**
  - Cómo está hecho el juego: `STYLEGUIDE.md`, `docs/CHARACTERS.md`, `docs/` en general.
  - Qué hay que codear: `NEXT_TASKS.md` (raíz) — desglose fino de épicas, pendientes de
    sesión, decisiones técnicas y sospechas de bug. Los agentes lo escriben, actualizan
    y borran al absorberlo en la agenda. Una épica del vault se desglosa acá en los
    pasos reales de código y arte.
- Regla: si es "la épica y el roadmap", está en el vault. Si es "el paso de código de
  hoy", está en `NEXT_TASKS.md`. Si es "cómo está hecho el juego", está en los docs.
- No duplicar planes macro acá. `BASKET_PLAN.md` es histórico: el plan vivo (gran
  escala) está en el vault.

## Reglas
- Se entra siempre por `main.tscn` (flujo menú → play → summary). Prohibido bootear la cancha directo.
- Una tarea termina con la tubería de tests en verde: si algún test falla, la tarea no está terminada.

## Estructura: no la hardcodees
- Es un juego en desarrollo: el árbol cambia seguido. Para saber dónde está algo, leé el árbol real del repo, no un listado de acá.
- Los `.md` de este repo describen diseño y decisiones, no inventarios de archivos. Si un doc nombra archivos, que sean pocos y estables (entry points, wrappers).
- Lo estable que sí vale saber: `main.gd` + `base_view.gd` manejan el flujo de pantallas (`go_to(...)`, datos vía `set_data_from_main()` / `data_from_stage`).

## Verificación (bash rápidos para test)
- `godot --headless --path . --import`
- `godot --headless --path . res://main.tscn --quit-after 120`
- `godot --headless --path . -s res://tests/run_tests.gd` → `TESTS PASSED`
- `.\tests\run_tests.ps1` → wrapper: import + tubería + resumen PASS/FAIL (exit code 0/1)
