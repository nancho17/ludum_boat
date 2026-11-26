# Basket Multi — Ship Plan (AGDG MVP → Steam demo → MP only if traction)

> **Histórico.** El plan vivo está en el vault:
> `Documents/Obsidian Vault/GameDev-Plan/02a Plan Basket AGDG MVP.md`.
> Este archivo se mantiene como contexto de arquitectura y roadmap. Las tareas,
> las fechas y el estado mandan en el vault, no acá.

Target: **6–9 nov AGDG Jam** (https://itch.io/jam/agdg-demo-day-71).
Submissions open 6 nov 12:00 → 9 nov 12:00. Feature-complete vie 6, submit sáb 7 (buffer lun 9).
Solo-only MVP. No netcode in MVP. No 1vs1 prototype in MVP.
Project: `intentos/ludum_b` (Godot 4.7, Jolt Physics).
Food track (priority #1): see Obsidian `GameDev-Plan/05 Income Track.md`.

## Context from Obsidian vault (read these first)

- `02a Plan Basket AGDG MVP.md` — 30-day sprint checklist (the one we execute)
- `02b Plan Basket Post-Jam v1.md` — 1vs1 prototype, Steam, multiplayer (post-gate)
- `03 Calendario y Gantt.md` — dates, v5 with real AGDG
- `06 Real Game Dev Life Gantt.md` — day type, health rules, no burnout
- `07 Carrera Gamedev.md` — how this ships into portfolio/job hunt

## FPC decision (locked)

- Current: `addons/fpc/` = Colormatic Studios Quality Godot First Person
  Controller v2 (MIT). Used by `play_scenarios/court_01/court_01.tscn`.
- Verdict: crappy but ships MVP. Do NOT update it. Replace later with own rewrite.
- Addon policy: `addons/` stays git-ignored / standalone (binaries, works as-is).
  Exception: FPC is script-like, so the rewrite gets versioned in-project as
  `general/player/fpc_custom.gd` (+ `.tscn`). `addons/fpc/` stays frozen until
  the swap, then it gets deleted from the dependency list.
- Rule: never edit addon files directly. Tune only via its exports
  (base_speed, sprint_speed, jump_velocity, mouse_sensitivity).
- Replacement seam: keep all game code talking to `general/game_char/game_char.gd`
  (wrapper), never to `addons/fpc/character.gd` directly. When `fpc_custom`
  is ready, swap the child node + keep the same method names
  (`get_player_camera()`, `get_cam()`).

## MVP scope lock (AGDG 30-day sprint, 2-min solo vs bot)

Keep: charge-throw (`game_char.gd` action_1 hold → release),
grab toggle (action_2), Jolt ball, 1 graybox court, 1 hoop, 1 ball,
2:00 timer, score + streak + best in `user://`,
menu → play → summary via `main.gd + base_view.gd`.
Bot: 3-state machine only (chase → grab → shoot with miss chance). No GOAP in MVP.

## Must-fix (in order, 5 weeks of 6h/day)

1. **Limpieza + flujo (week 1, 8–12 oct):**
   - `config/name="Basket Multi"` in project.godot — already done
   - Update `README.md` (currently says "boat simulator") → Basket Multi
   - Delete commented-out preloads in `main.gd` + dead `mission_data` dict
   - Wire `court_01.tscn` as play scene in `main.gd` (stop booting directly)
   - Smoke: `godot --headless --path . --import` and menu→play→summary loop

2. **Assets + ambiente (week 2, 13–24 oct):**
   - Lock **Portal 2 / vectorheart** style (`STYLEGUIDE.md`) + 1 signature element
     (orange emissive rim)
   - Pack CC0 (Quaternius / Kenney / Poly Pizza w/ license verified)
   - Court + hoop + ball + bleachers + background, bake lighting
   - Sound: swoosh + bounce + loop music (CC0)
   - `CREDITS.md` with every asset + license

3. **Físicas aro + tiro (week 3, 25–31 oct):**
   - `ring_basket.gd`: outside HeightMapShape → torus rim StaticBody3D +
     cylinder Area3D score zone
   - `game_char.gd`: charge bar + crosshair spread, tune
     `force = 2.5 + 6.66 * charge (clamp 3.0s)`, `bullet_speed 8.0`
   - Remove debug auto-aim `action_3` (`_super_automated_launch`)
   - Fix grab/release print inversion in `_grab_ball()`
   - Auto-respawn ball + out-of-bounds reset

4. **Loop 2min + score + bot (week 4, 27–30 oct):**
   - `score_area.gd` `point_from_player(15)` → HUD + streak + best `user://`
   - Countdown 2:00 + win/lose + replay/menu buttons
   - Bot 3-state: chase → grab → shoot with tunable miss rate
   - Smoke each step: menu → play → timeout → summary → replay

5. **Polish + transition (week 5, 31 oct – 4 nov):**
   - `ui/transition_overlay.tscn` async (pattern from `newproto/NEXT_STEPS.md`,
     min visible 0.6s + null-guard)
   - HUD coherent with visual style (charge bar, timer, score)
   - 2-browser web test (Chrome + Firefox)
   - Itch page draft: screenshots + description + tags
   - Bug-bash 1 day

6. **AGDG submit (5–9 nov):**
   - **5 nov: feature-complete. Nothing new after this.**
   - 6 nov: submit AGDG (first day = max community visibility)
   - 7-9 nov: polish based on jam feedback if worth it

## Hard-cut (NOT in MVP)

Multiplayer netcode, lobbies/chat, rollback, 1vs1 prototype (steal/fake/
crossover), settings popup (only transition overlay), animations player,
extra courts, career mode, leaderboard servers.
All of this goes to `02b Plan Basket Post-Jam v1.md` (post-gate 14 nov).

## Out of v0 (renamed from earlier version)

Same as Hard-cut above.

## Gates

- v1 Steam demo (same MVP + Steamworks demo config, async leaderboards):
  only if AGDG feedback asks for rematch/longer OR top-half jam rank.
- v2 full 1v1 (host-authoritative P2P + lobby chat first, rollback + GOAP last):
  only if demo converts. This is what justifies the $100 Steam fee.

## First commands for in-folder instance

```powershell
godot --headless --path . --import
godot --headless --path . res://main.tscn --quit-after 120
```

Tune baseline: force = 2.5 + 6.66 * charge (clamp 3.0s), bullet_speed 8.0.
Smoke each step: menu → play → timeout → summary → replay.

## Renombrar carpeta (only when close to ship, not now)

- `ludum_boat/` → `basket_multi/`
- Godot re-scans, regenerates `.godot/` + `.import/`
- Risk: some assets reference absolute UIDs, may need manual fix
- Do it AFTER MVP feature-complete (5 nov), before itch page draft

## Food track reminder

Basket must not eat the income track. 4 h/día fijos de income hasta $600/mes.
Ver `05 Income Track.md`.
