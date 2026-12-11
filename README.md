# Basket Multi

Basketball arcade para itch.io — solo vs bot, partidas de 2 minutos.

- **Motor:** Godot 4.7 (Forward+ / Jolt Physics)
- **Jam objetivo:** AGDG Demo Day 71 (6–9 nov 2026)
- **Estado:** MVP en desarrollo (ver `BASKET_PLAN.md`, histórico; el plan vivo vive en el vault de Obsidian)

## Documentación

- `docs/BASKET_MULTI.md`: visión del juego, mundo, escenarios, dirección audiovisual,
  rendering y backlog de sistemas diegéticos.
- `STYLEGUIDE.md`: paleta, materiales y reglas visuales concretas.
- `docs/RULES.md` / `docs/CHARACTERS.md`: reglas de juego y diseño de personajes.
- `NEXT_TASKS.md`: tareas concretas, pendientes y sospechas técnicas de sesión.

## Estructura

Referencia rápida por carpetas — el árbol real manda.

```
main.gd / base_view.gd   # flujo de pantallas: menu -> play -> summary
main_menu/               # menu principal
play_scenarios/          # escenarios ordenados: court_proto_01, edif_old_02, ice_baby_03
summary/                 # pantalla final del partido
general/                 # codigo compartido: wrapper del jugador, bot, fisicas (pelota), env, score
characters/              # rigs y escenas base de personajes
tests/                   # tests headless (flow, bot)
addons/                  # fpc, effekseer, dialogue_manager — no editar
```

## Reglas del proyecto

- El juego **siempre** se entra por `main.tscn`; prohibido bootear la cancha directo.
- El wrapper del jugador es `general/game_char/game_char.gd`; nunca tocar `addons/fpc/`.
- `game_data` (score, best) viaja entre pantallas via `BaseView.set_data_from_main()` /
  `data_from_stage`.

## Comandos

```powershell
# importar assets
godot --headless --path . --import

# smoke del flujo (menu -> play -> summary)
godot --headless --path . res://main.tscn --quit-after 120

# tests headless
godot --headless --path . -s res://tests/flow_test.gd   # -> FLOW TESTS PASSED
godot --headless --path . -s res://tests/bot_test.gd    # -> BOT TESTS PASSED
```

## Addons

- **[FPC](https://github.com/colormatic)** (Colormatic) — first person controller. No editar; se ajusta solo por exports.
- **[Effekseer for Godot](https://github.com/effekseer/EffekseerForGodot4)** — runtime de efectos ([Effekseer](https://effekseer.github.io/en/index.html)).
- **[Dialogue Manager](https://github.com/nathanhoad/godot_dialogue_manager)** — diálogos.
