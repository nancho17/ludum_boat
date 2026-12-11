extends RefCounted
## Caso: los tres botones de posesión del jugador.
##   click derecho -> tiro directo si tiene la pelota; agarra si está libre.
##   G             -> agarra si está libre; suelta (sin tiro) si la tiene.
##   click izq.    -> tiro oblicuo (carga + suelta).
##
## El tiro directo va hacia donde mira la cámara: el test comprueba que la
## pelota sale de la mano sin necesidad de carga.

const NAME := &"shots"
const MAX_FRAMES := 150

func run(h) -> void:
	var scenario: Node = h.load_scenario("res://play_scenarios/court_proto_01/court_proto_01.tscn")
	h.expect(scenario != null, "no se pudo cargar court_01")
	h.expect(h.player != null, "court_01 sin game_char (prop del root)")
	h.expect(h.ball != null, "court_01 sin ball (prop del root)")
	if h.failed:
		return

	# El bot no compite por la pelota durante el caso.
	h.teleport(h.bot, Vector3(80.0, 0.0, 80.0))

	# --- click derecho con la pelota libre: agarra -------------------------
	h.expect(not h.ball.is_linked, "la pelota del escenario no arranca libre")
	h.press(&"action_2")
	await h.pump(4)
	h.release(&"action_2")
	h.expect(h.holds_ball(h.player), "click derecho no agarró la pelota libre")

	# --- G con la pelota en la mano: suelta sin tirar ---------------------
	h.press(&"action_grab")
	await h.pump(4)
	h.release(&"action_grab")
	h.expect(not h.holds_ball(h.player), "G no soltó la pelota que tenía")
	h.expect(not h.has_event(&"shot"), "G soltó con tiro: tiene que ser suelta pasiva")

	# --- G con la pelota libre: agarra -------------------------------------
	h.press(&"action_grab")
	await h.pump(4)
	h.release(&"action_grab")
	h.expect(h.holds_ball(h.player), "G no agarró la pelota libre")

	# --- click derecho con la pelota en la mano: tiro directo --------------
	var ball: RigidBody3D = h.ball
	var before := ball.global_position
	h.press(&"action_2")
	await h.pump(4)
	h.release(&"action_2")
	await h.pump(6)
	h.expect(h.has_event(&"shot"), "click derecho no disparó el tiro directo")
	h.expect(not h.holds_ball(h.player), "el player sigue con la pelota tras el tiro directo")
	h.expect(ball.global_position.distance_to(before) > 0.5,
		"la pelota no se movió tras el tiro directo")

	# --- el tiro directo sale con magnitud fija (no escala con distancia) --
	var expected_speed: float = h.player.get("direct_shot_speed")
	var measured := ball.linear_velocity.length()
	h.expect(measured > expected_speed * 0.85 and measured < expected_speed * 1.35,
		"la magnitud del tiro directo no es la fija: %.2f (esperado %.2f)"
			% [measured, expected_speed])

	# --- click izquierdo: tiro oblicuo (carga + suelta) --------------------
	h.give_ball(h.player)
	h.press(&"action_1")
	await h.pump(12)
	h.release(&"action_1")
	await h.pump(6)
	h.expect(not h.holds_ball(h.player), "el click izquierdo no disparó el tiro oblicuo")
