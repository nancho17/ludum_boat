extends Node3D
## TestHarness — caja de herramientas de los tests de Basket Multi.
## Vive como script raíz de tests/test_lab.tscn; los casos (tests/cases/*.gd)
## hablan SOLO con esta API, nunca con la cancha directo.
##
## Reglas de oro:
## - Los casos NUNCA hacen await libre: todo avance de física pasa por
##   pump(), que cuenta frames contra el presupuesto del caso (max_frames).
##   Imposible simular 25 s sin que se vea.
## - Los estados se arman por arrange (spawn/teleport/give_ball), no se
##   esperan milagros físicos. Se asienta por eventos y estado.
## - El input real se inyecta con press()/release()/mouse_move() para cubrir
##   el mismo camino que usa el player (game_char). El multiplayer futuro
##   enchufa acá las input pipes.

signal event_logged(name: StringName)

const BALL_SCENE := preload("res://general/basket_ball/basket_pupet.tscn")

## Escenario bajo prueba (hijo de este nodo tras load_scenario()).
var scenario: Node = null
## Refs descubiertas del escenario (duck typing: propiedades del root y
## nodos por grupo, sin hardcodear la estructura interna).
var ball: RigidBody3D = null
var player: Variant = null
var bot: Variant = null
var score_area: Variant = null

## Presupuesto de frames del caso actual (lo setea el runner; tope 300).
var max_frames: int = 120
## Frames de física consumidos por pump() en el caso actual.
var used_frames: int = 0
## Motivos de fallo del caso actual (vacío = PASS).
var failures: Array[String] = []
## Log de eventos de señales (ball_grabbed, shot, point_from_player, ...).
var events: Array[StringName] = []

var failed: bool:
	get:
		return not failures.is_empty()


## Limpia el estado entre casos. Lo llama el runner.
func reset() -> void:
	used_frames = 0
	failures.clear()
	events.clear()


# --- arrange (estados conocidos en 1 línea) ----------------------------

## Instancia el escenario bajo prueba y descubre sus refs conocidas.
func load_scenario(path: String) -> Node:
	if scenario != null:
		fail("load_scenario: ya hay un escenario cargado")
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		fail("load_scenario: no existe %s" % path)
		return null
	scenario = packed.instantiate()
	add_child(scenario)
	ball = _prop(scenario, "ball")
	player = _prop(scenario, "game_char")
	score_area = _prop(scenario, "score_area")
	bot = _find_in_group(scenario, &"bot")
	if player != null:
		watch(player)
	if bot != null:
		watch(bot)
	if score_area != null:
		_connect_event(score_area, &"point_from_player")
		_connect_event(score_area, &"point_from_bot")
	return scenario


## Pelota nueva (basket_pupet.tscn) en una posición conocida.
## Actualiza self.ball: los casos siguen hablando de "la pelota".
func spawn_ball(pos: Vector3) -> RigidBody3D:
	var b := BALL_SCENE.instantiate() as RigidBody3D
	if b == null:
		fail("spawn_ball: basket_pupet.tscn no instancia un RigidBody3D")
		return null
	add_child(b)
	b.global_position = pos
	ball = b
	return b


## Player nuevo duplicando el arquetipo del escenario (el game_char real).
func spawn_player() -> Node:
	return _duplicate_actor(player, "TestPlayer")


## Bot nuevo duplicando el arquetipo del escenario (el nodo del grupo "bot").
func spawn_bot() -> Node:
	return _duplicate_actor(bot, "TestBot")


## Teletransporta un actor (o su body) a un estado conocido. Cero velocidad.
func teleport(actor: Node, pos: Vector3) -> void:
	var target := _body_of(actor)
	if target == null:
		fail("teleport: actor sin body (%s)" % str(actor))
		return
	target.global_position = pos
	if target is CharacterBody3D:
		target.velocity = Vector3.ZERO
	elif target is RigidBody3D:
		target.linear_velocity = Vector3.ZERO
		target.angular_velocity = Vector3.ZERO


## El actor queda con la pelota en la mano: estado conocido, sin física.
func give_ball(actor: Node) -> void:
	var cc := _char_controlable_of(actor)
	if cc == null:
		fail("give_ball: actor sin CharControlable (%s)" % str(actor))
		return
	if ball == null:
		fail("give_ball: no hay pelota (load_scenario o spawn_ball primero)")
		return
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO
	ball.global_position = cc.holder.global_position
	if not cc.grab_ball():
		fail("give_ball: grab_ball() rechazó (¿pelota ligada a otro?)")


## true si el actor tiene la pelota en su holder.
func holds_ball(actor: Node) -> bool:
	var cc := _char_controlable_of(actor)
	if cc == null:
		fail("holds_ball: actor sin CharControlable (%s)" % str(actor))
		return false
	return cc.has_ball()


## Tira la pelota desde un actor hacia un punto (si la tiene).
func shoot(actor: Node, target: Vector3, speed: float = 8.0) -> void:
	var cc := _char_controlable_of(actor)
	if cc == null:
		fail("shoot: actor sin CharControlable (%s)" % str(actor))
		return
	cc.shoot_to(target, speed)


## El GPUTrail3D que controla la pelota (el que referencia su controller).
func trail_of(ball_node: Node) -> GPUTrail3D:
	if ball_node == null:
		return null
	for child in ball_node.get_children():
		for p: Dictionary in child.get_property_list():
			if p["name"] == "trail":
				var t: Variant = child.get("trail")
				if t is GPUTrail3D:
					return t
	return null


## Posición del body de un actor (para colocar cosas relativas a él).
func pos_of(actor: Node) -> Vector3:
	var target := _body_of(actor)
	if target == null:
		fail("pos_of: actor sin body (%s)" % str(actor))
		return Vector3.ZERO
	return target.global_position


## Orienta un actor hacia otro (plano horizontal): rota el body y también el
## nodo de puntería (aim_ref), que es el que define tiros y barridos de robo.
## Ojo: el FPC redirige la rotación del body a la cabeza en _ready, así que
## mirar con el body solo no alcanza.
func face(actor: Node, target: Node) -> void:
	var body_node := _body_of(actor)
	if body_node == null:
		fail("face: actor sin body (%s)" % str(actor))
		return
	var to := pos_of(target)
	to.y = body_node.global_position.y
	if body_node.global_position.distance_to(to) >= 0.01:
		body_node.look_at(to, Vector3.UP)
	var cc := _char_controlable_of(actor)
	var aim: Node3D = cc.aim_ref if cc != null else null
	if aim != null:
		var aim_to := pos_of(target)
		aim_to.y = aim.global_position.y
		if aim.global_position.distance_to(aim_to) >= 0.01:
			aim.look_at(aim_to, Vector3.UP)


# --- física (única vía de avance) --------------------------------------

## Avanza la física N ticks, contando contra el presupuesto del caso.
## Pasarse del presupuesto = FAIL del caso. Nunca hay await libre.
func pump(frames: int) -> void:
	for i in frames:
		if failed:
			return
		if used_frames >= max_frames:
			fail("frame budget excedido: %d/%d frames" % [used_frames, max_frames])
			return
		await get_tree().physics_frame
		used_frames += 1


# --- aserciones y eventos ----------------------------------------------

## Aserción: si la condición no se cumple, registra FAIL con motivo.
func expect(cond: bool, msg: String) -> void:
	if not cond:
		fail(msg)


func fail(msg: String) -> void:
	failures.append(msg)


## true si el evento ya pasó en este caso.
func has_event(event_name: StringName) -> bool:
	return event_name in events


## Suscribe un actor (o su CharControlable) al log de eventos.
func watch(actor: Node) -> void:
	var cc := _char_controlable_of(actor)
	if cc == null or cc.has_meta(&"test_watched"):
		return
	cc.set_meta(&"test_watched", true)
	_connect_event(cc, &"ball_grabbed")
	_connect_event(cc, &"ball_released")
	_connect_event(cc, &"charged")
	_connect_event(cc, &"shot")


# --- input real (mismo camino que teclado/mouse del player) ------------

func press(action: StringName) -> void:
	Input.action_press(action)
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	Input.parse_input_event(ev)


func release(action: StringName) -> void:
	Input.action_release(action)
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = false
	Input.parse_input_event(ev)


func mouse_move(rel: Vector2) -> void:
	var ev := InputEventMouseMotion.new()
	ev.relative = rel
	Input.parse_input_event(ev)


# --- internos ----------------------------------------------------------

## Conecta una señal conocida al log de eventos (la aridad se resuelve acá;
## las señales nuevas se agregan en el match de abajo).
func _connect_event(node: Object, signal_name: StringName) -> void:
	if node == null or not node.has_signal(signal_name):
		return
	var meta_name := "test_ev_" + String(signal_name)
	if node.has_meta(meta_name):
		return
	node.set_meta(meta_name, true)
	match signal_name:
		&"ball_grabbed", &"ball_released":
			node.connect(signal_name, func() -> void: _log_event(signal_name))
		&"charged":
			node.connect(signal_name, func(_force: float) -> void: _log_event(signal_name))
		&"shot":
			node.connect(signal_name, func(_target: Vector3, _speed: float) -> void: _log_event(signal_name))
		&"point_from_player", &"point_from_bot":
			node.connect(signal_name, func(_points: int) -> void: _log_event(signal_name))
		_:
			fail("_connect_event: aridad desconocida para %s" % signal_name)


func _log_event(event_name: StringName) -> void:
	events.append(event_name)
	event_logged.emit(event_name)


func _duplicate_actor(archetype: Node, new_name: String) -> Node:
	if archetype == null:
		fail("_duplicate_actor: el escenario no tiene ese arquetipo")
		return null
	var copy: Node = archetype.duplicate()
	copy.name = new_name
	add_child(copy)
	watch(copy)
	return copy


## El CharControlable de un actor: si es el propio, una property suya
## (game_char/bot) o un hijo directo.
func _char_controlable_of(actor: Node) -> CharControlable:
	if actor == null:
		return null
	if actor is CharControlable:
		return actor
	var direct: Variant = _prop(actor, "char_controlable")
	if direct is CharControlable:
		return direct
	for child in actor.get_children():
		if child is CharControlable:
			return child
	return null


## El body que se mueve/teletransporta: el propio, su property `body`
## (contrato común de actores) o sí mismo.
func _body_of(actor: Node) -> Node3D:
	if actor == null:
		return null
	if actor is CharacterBody3D:
		return actor
	var body: Variant = _prop(actor, "body")
	if body is Node3D:
		return body
	if actor is Node3D:
		return actor
	return null


## Property por nombre sin hardcodear (null si el objeto no la tiene).
func _prop(node: Object, prop_name: String) -> Variant:
	if node == null:
		return null
	for p: Dictionary in node.get_property_list():
		if p["name"] == prop_name:
			return node.get(prop_name)
	return null


func _find_in_group(node: Node, group_name: StringName) -> Node:
	for child in node.get_children():
		if child.is_in_group(group_name):
			return child
		var found: Node = _find_in_group(child, group_name)
		if found != null:
			return found
	return null
