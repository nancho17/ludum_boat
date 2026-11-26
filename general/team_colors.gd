class_name TeamColors
extends RefCounted
## Colores de equipo: los visuales (el trail de la pelota, etc.) consultan acá
## para saber de qué equipo es cada acción. El criterio de equipo es el mismo
## que score_area.gd: el bot está en grupo "bot", el resto es del jugador.
##
## Por ahora los colores son fijos (azul/rojo). Cuando el jugador defina su
## color al empezar a jugar, se guarda en user://basket_multi.cfg (mismo
## archivo que ScoreStore). Semilla de la futura clase TeamData (score,
## players, faults, composition).

const SAVE_PATH := "user://basket_multi.cfg"
const SECTION := "team"
const KEY_PLAYER_COLOR := "player_color"

const DEFAULT_PLAYER_COLOR := Color.BLUE
const DEFAULT_BOT_COLOR := Color.RED

static func player_color() -> Color:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return DEFAULT_PLAYER_COLOR
	var color: Color = cfg.get_value(SECTION, KEY_PLAYER_COLOR, DEFAULT_PLAYER_COLOR)
	return color

static func bot_color() -> Color:
	return DEFAULT_BOT_COLOR

## Para cuando el jugador elija su color al arrancar a jugar.
static func set_player_color(color: Color) -> void:
	var cfg := ConfigFile.new()
	cfg.load(SAVE_PATH)
	cfg.set_value(SECTION, KEY_PLAYER_COLOR, color)
	cfg.save(SAVE_PATH)

## Color según quién tiró / anotó / tocó la pelota por última vez.
static func color_for(scorer: Node) -> Color:
	if scorer != null and scorer.is_in_group("bot"):
		return bot_color()
	return player_color()
