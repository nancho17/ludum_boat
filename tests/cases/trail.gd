extends RefCounted
## Caso: el trail de la pelota se prende al tirar y se apaga al agarrar.
## El control es `emitting` del GPUTrail3D: prender/apagar no debe tocar
## `length` (su setter reinicia el sistema y cambiaba amount/lifetime en
## caliente, lo que rompía el render del ring buffer).

const NAME := &"trail"
const MAX_FRAMES := 30

func run(h) -> void:
	var scenario: Node = h.load_scenario("res://play_scenarios/court_proto_01/court_proto_01.tscn")
	h.expect(scenario != null, "no se pudo cargar court_01")
	h.expect(h.ball != null, "court_01 sin ball (prop del root)")
	h.expect(h.bot != null, "court_01 sin bot (grupo 'bot')")
	if h.failed:
		return

	var trail: GPUTrail3D = h.trail_of(h.ball)
	h.expect(trail != null, "la pelota no expone un GPUTrail3D controlado")
	if h.failed:
		return

	# arrange: pelota libre -> el trail arranca apagado
	h.expect(not trail.emitting, "el trail arranca emitiendo con la pelota libre")

	# agarrada: sigue apagado
	h.give_ball(h.player)
	await h.pump(2)
	h.expect(not trail.emitting, "el trail emite con la pelota agarrada")

	# lanzada: se prende
	h.shoot(h.player, h.ball.global_position + Vector3(0.0, 3.0, 5.0))
	await h.pump(3)
	h.expect(trail.emitting, "el trail no se prendió al lanzar")
	h.expect(not h.holds_ball(h.player), "el player siguió con la pelota después del tiro")

	# vuelve a la mano: se apaga de nuevo
	h.give_ball(h.player)
	await h.pump(2)
	h.expect(not trail.emitting, "el trail no se apagó al agarrar la pelota")
