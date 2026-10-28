# Basket Multi

Basketball arcade para itch.io — solo vs bot, partidas de 2 minutos.

- **Motor:** Godot 4.7 (Forward+ / Jolt Physics)
- **Jam objetivo:** AGDG Demo Day 71 (6–9 nov 2026)
- **Estado:** MVP en desarrollo (ver `BASKET_PLAN.md`)

## Estructura

```
main.gd                  # flujo de pantallas: menu -> play -> summary
base_view.gd             # clase base de las pantallas
main_menu/               # menu principal
play_scenarios/court_01/ # cancha (escena de juego)
summary/                 # pantalla final del partido
general/                 # codigo compartido (player wrapper, rope/ball, env, stats)
test_scenarios/          # pruebas tecnicas (rope, harpoon)
addons/                  # FPC (first person controller) — no editar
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

# smoke del flujo (menu -> play)
godot --headless --path . res://main.tscn --quit-after 120
```

## Addons Used

#### [Effekseer for Godot](https://github.com/effekseer/EffekseerForGodot4)

This is the Effekseer's runtime plugin for Godot Engine.
You will be able to show the effects that was created with Effekseer.

[Effekseer](https://effekseer.github.io/en/index.html)
