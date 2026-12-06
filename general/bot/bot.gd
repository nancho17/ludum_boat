extends Node3D
## Bot 3-estados: chase -> grab -> shoot. Sin GOAP (MVP).
## Este script es SOLO el controlador (decide qué hacer); el personaje es su
## CharControlable (movimiento, pelota, identidad). Igual que el input de PC
## o el multiplayer futuro: todos hablan con la misma API.
## No hardcodea la cancha: solo la pelota y el aro entran por export. El cuerpo,
## manos y CharControlable pertenecen a bot.tscn.

@export var ball: RigidBody3D
@export var target_score: Marker3D
## Mismo contrato que GameChar: raíz Node3D, Body móvil y rig reemplazable.
@onready var body: CharacterBody3D = $Body
@onready var char_controlable: CharControlable = $CharControlable

@export_group("Tuning")
@export var grab_range: float = 1.4
@export var shot_range: float = 5.0
@export var shot_delay: float = 0.6
@export var miss_rate: float = 0.35
@export var shot_cooldown: float = 1.5
## altura del arco por encima del aro; la velocidad se calcula por distancia
@export var shot_apex_height: float = 1.0

@export var scenario_gravity: float = 9.8
enum State { CHASE, CARRY, SHOOT, COOLDOWN }

var state: State = State.CHASE
var _timer: float = 0.0
var grabs: int = 0
var shots: int = 0

func _ready() -> void:
	if ball == null:
		push_error("Bot: falta asignar ball desde la cancha")
	if target_score == null:
		push_error("Bot: falta asignar target_score desde la cancha")
	char_controlable.ball = ball

func _physics_process(delta: float) -> void:
	if body.is_on_floor():
		body.velocity.y = 0.0
	else:
		body.velocity.y -= scenario_gravity * delta

	match state:
		State.CHASE:
			_chase()
		State.CARRY:
			_carry()
		State.SHOOT:
			_shoot(delta)
		State.COOLDOWN:
			_cooldown(delta)

	body.move_and_slide()

func _chase() -> void:
	if ball == null:
		return
	if _has_ball():
		# Ya la tiene (p.ej. al arrancar la jugada): no persigue su propia pelota.
		state = State.CARRY
		return
	if _flat(ball.global_position - body.global_position).length() <= grab_range and not _held_by_player():
		_grab()
		return
	char_controlable.move_towards(ball.global_position)

func _carry() -> void:
	if not _has_ball():
		state = State.CHASE
		return
	if _flat(target_score.global_position - body.global_position).length() <= shot_range:
		state = State.SHOOT
		_timer = 0.0
		return
	char_controlable.move_towards(target_score.global_position)

func _shoot(delta: float) -> void:
	if not _has_ball():
		state = State.CHASE
		return
	char_controlable.stop()
	_timer += delta
	if _timer < shot_delay:
		return

	var aim := target_score.global_position + _miss_offset()
	char_controlable.shoot_to(aim, _shot_speed_to(aim))
	shots += 1
	state = State.COOLDOWN
	_timer = 0.0

func _cooldown(delta: float) -> void:
	char_controlable.stop()
	_timer += delta
	if _timer >= shot_cooldown:
		state = State.CHASE
		_timer = 0.0

func _grab() -> void:
	if char_controlable.grab_ball():
		grabs += 1
	state = State.CARRY

func _has_ball() -> bool:
	return char_controlable.has_ball()

func _held_by_player() -> bool:
	return char_controlable.ball_held_by_other()

func _miss_offset() -> Vector3:
	return Vector3(randf_range(-1.0, 1.0), randf_range(-0.2, 0.6), randf_range(-1.0, 1.0)) * miss_rate

## Velocidad para que la pelota llegue a aim bajando, con el arco shot_apex_height por encima de aim.
func _shot_speed_to(aim: Vector3) -> float:
	var from := char_controlable.holder.global_position
	var dy := aim.y - from.y
	var up_speed := sqrt(2.0 * scenario_gravity * maxf(dy + shot_apex_height, 0.0))
	var flight := (up_speed + sqrt(2.0 * scenario_gravity * shot_apex_height)) / scenario_gravity
	return from.distance_to(aim) / flight

func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)
