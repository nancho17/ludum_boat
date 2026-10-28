class_name ScoreStore
extends RefCounted
## Records persistentes del jugador (best score) en user://.
## B4 suma streak aca; por ahora solo el record.

const SAVE_PATH := "user://basket_multi.cfg"
const SECTION := "stats"
const KEY_BEST := "best"

static func get_best() -> int:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return 0
	return int(cfg.get_value(SECTION, KEY_BEST, 0))

static func set_best(value: int) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value(SECTION, KEY_BEST, value)
	cfg.save(SAVE_PATH)

## Guarda el score si supera el record. Devuelve el record vigente.
static func register_score(score: int) -> int:
	var best := get_best()
	if score > best:
		set_best(score)
		best = score
	return best
