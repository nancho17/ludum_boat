extends RefCounted
## Caso de humo: valida que la infraestructura de testing vive.
## Carga court_01, bombea unos frames y asienta que lab + harness andan.
## No valida gameplay: eso es trabajo del catálogo (próxima tarea).

const NAME := &"smoke_lab"
const MAX_FRAMES := 60

func run(h) -> void:
	var scenario: Node = h.load_scenario("res://play_scenarios/court_proto_01/court_proto_01.tscn")
	h.expect(scenario != null, "no se pudo cargar court_01")
	h.expect(h.ball != null, "court_01 sin ball (prop del root)")
	h.expect(h.player != null, "court_01 sin game_char (prop del root)")
	h.expect(h.bot != null, "court_01 sin bot (grupo 'bot')")
	if h.player != null:
		h.expect(h.player.get_cam() != null, "game_char sin cámara válida")
	if h.failed:
		return
	await h.pump(30)
	h.expect(h.used_frames >= 30, "pump no avanzó la física: %d frames" % h.used_frames)
