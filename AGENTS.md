# Basket Multi — parámetros de trabajo

Godot · Jolt Physics. Plan y agenda: Obsidian `GameDev-Plan/02a Plan Basket AGDG MVP.md`.

## Ley
- Una tarea por sesión: solo el checkbox de la agenda. Lo que esté fuera de tarea se anota y se avisa, no se arregla.

## Capas (dónde vive cada cosa)
- **Este repo = arquitectura del juego.** Cómo está hecho, cómo se decide:
  `STYLEGUIDE.md` (estilo y materiales), `docs/CHARACTERS.md` (personajes), `docs/` en general.
- **Vault = planes y tareas.** `C:\Users\herda\Documents\Obsidian Vault\GameDev-Plan\`
  — vive `02a Plan Basket AGDG MVP.md` (el que manda), el Dashboard y la agenda.
- Regla: si es "qué hago hoy", está en el vault. Si es "cómo está hecho el juego", está acá.
- No duplicar planes acá. `BASKET_PLAN.md` es histórico: el plan vivo está en el vault.

## Reglas
- Se entra siempre por `main.tscn` (flujo menú → play → summary). Prohibido bootear la cancha directo.

## Estructura: no la hardcodees
- Es un juego en desarrollo: el árbol cambia seguido. Para saber dónde está algo, leé el árbol real del repo, no un listado de acá.
- Los `.md` de este repo describen diseño y decisiones, no inventarios de archivos. Si un doc nombra archivos, que sean pocos y estables (entry points, wrappers).
- Lo estable que sí vale saber: `main.gd` + `base_view.gd` manejan el flujo de pantallas (`go_to(...)`, datos vía `set_data_from_main()` / `data_from_stage`).

## Verificación (bash rápidos para test)
- `godot --headless --path . --import`
- `godot --headless --path . res://main.tscn --quit-after 120`
- `godot --headless --path . -s res://tests/run_tests.gd` → `TESTS PASSED`
- `.\tests\run_tests.ps1` → wrapper: import + tubería + resumen PASS/FAIL (exit code 0/1)
