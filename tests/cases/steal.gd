extends RefCounted
## Caso: robo de pelota (botón de robo + barrido físico de la mano).
## Regla del diseño: el barrido tiene que "apuntar" a la pelota — robar de lejos
## no transfiere nada; robar cerca del portador le saca la pelota.

const NAME := &"steal"
const MAX_FRAMES := 90

func run(h) -> void:
	var scenario: Node = h.load_scenario("res://play_scenarios/court_proto_01/court_proto_01.tscn")
	h.expect(scenario != null, "no se pudo cargar court_01")
	h.expect(h.player != null, "court_01 sin game_char (prop del root)")
	h.expect(h.bot != null, "court_01 sin bot (grupo 'bot')")
	if h.failed:
		return

	# arrange: la pelota la tiene el bot durante toda la escena
	h.give_ball(h.bot)
	h.expect(h.holds_ball(h.bot), "give_ball no dejó la pelota en el bot")

	# robo de lejos: el barrido no llega, la pelota no cambia de manos
	h.teleport(h.player, h.pos_of(h.bot) + Vector3(6.0, 0.0, 0.0))
	h.face(h.player, h.bot)
	h.press(&"action_4")
	await h.pump(20)
	h.release(&"action_4")
	h.expect(not h.holds_ball(h.player), "robar de lejos transfirió la pelota")
	h.expect(h.holds_ball(h.bot), "el bot perdió la pelota sin robo encima")

	# robo de cerca: el barrido toca la pelota y la transfiere
	h.teleport(h.player, h.pos_of(h.bot) + Vector3(1.0, 0.0, 0.0))
	h.face(h.player, h.bot)
	h.press(&"action_4")
	await h.pump(20)
	h.release(&"action_4")
	if not h.holds_ball(h.player):
		# segundo intento: el bot camina con la pelota durante el primer barrido
		h.teleport(h.player, h.pos_of(h.bot) + Vector3(1.0, 0.0, 0.0))
		h.face(h.player, h.bot)
		h.press(&"action_4")
		await h.pump(20)
		h.release(&"action_4")
	h.expect(h.holds_ball(h.player), "robar de cerca no le dio la pelota al jugador")
	h.expect(not h.holds_ball(h.bot), "el bot sigue con la pelota tras el robo")
