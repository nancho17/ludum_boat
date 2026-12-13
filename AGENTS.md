# Basket Multi — parámetros de trabajo

Godot · Jolt Physics.

## Ley
- Una tarea por sesión: solo la tarea acordada.
  Lo que esté fuera de tarea se anota en `NEXT_TASKS.md` y se avisa; no se arregla.

## Reglas
- Al empezar la tarea, preguntar: "¿Esta task se verifica con la suite de tests, o
  cierra por prueba/revisión tuya?"
- Se entra siempre por `main.tscn` (flujo menú → play → summary).
- Si un test falla en código que esta sesión no tocó, es preexistente: se anota en
  `NEXT_TASKS.md` y se avisa.

## Dónde vive cada cosa
- Cómo está hecho el juego: `STYLEGUIDE.md`, `docs/CHARACTERS.md`, `docs/` en general.
- Qué hay que codear: `NEXT_TASKS.md` (raíz) — pasos de código, pendientes de sesión,
  decisiones técnicas y sospechas de bug. Los agentes lo escriben y actualizan; el user
  decide cuándo se borra.

## Estructura
- Es un juego en desarrollo: el árbol cambia seguido. Para saber dónde está algo, leé el árbol real del repo.
- Los `.md` de este repo describen diseño y decisiones, no inventarios de archivos. Si un doc nombra archivos, que sean pocos y estables (entry points, wrappers).
- Lo estable que sí vale saber: `main.gd` + `base_view.gd` manejan el flujo de pantallas (`go_to(...)`, datos vía `set_data_from_main()` / `data_from_stage`).

## Verificación de juego en godot
- `godot --headless --path . --import`
- `godot --headless --path . res://main.tscn --quit-after 120`
- `godot --headless --path . -s res://tests/run_tests.gd` → `TESTS PASSED`
- `.\tests\run_tests.ps1` → wrapper: import + tubería + resumen PASS/FAIL (exit code 0/1)
