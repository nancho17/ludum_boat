extends Node3D
## Wrapper del personaje del jugador: traduce el input de la PC a la API de
## CharControlable. Regla de costura (BASKET_PLAN.md): el juego habla con este
## wrapper (get_player_camera(), get_cam()), nunca con los nodos internos del
## cuerpo del personaje.
##
## Controles del jugador (ver docs/RULES.md):
##   Click izq. -> tiro OBICUO: mantener carga, soltar lanza (el tiro para lanzar).
##   Click der. -> tiro DIRECTO: rápido y plano. Sin pelota libre, agarra.
##   G         -> possessions: agarra si está libre, suelta (sin tiro) si la tenés.
##   E         -> robo.

signal pressed_force(gameplay_force: float)
signal mouse_capture_toggle_requested

const MAX_TIME_FORCE := 3.0

@export var basket_pupet: RigidBody3D

@export_group("Tiro directo")
## Magnitud del tiro directo (m/s): fija, no depende de la distancia.
@export var direct_shot_speed: float = 18.0
## Desviación estándar del cono de error del tiro directo (grados).
@export var direct_shot_spread_degrees: float = 1.0
## Alcance máximo del rayo de puntería (m).
@export var direct_shot_max_range: float = 30.0

## cuerpo + controlador first-person del jugador (general/player/fpc)
@onready var body: FirstPersonController = $Body
## rig compartido y reemplazable: cuerpo, cabeza y manos (characters/base/base_char)
@onready var char_rig: BaseChar = $Body/BaseChar
## Componente de gameplay cableado dentro de game_char.tscn.
@onready var char_controlable: CharControlable = $CharControlable
## Marcador temporal de debug: se ubica donde cae el tiro del jugador.
@onready var mesh_test: MeshInstance3D = $MeshTest

var launch_gameplay_force: float = 0.0
var left_mesh_material: StandardMaterial3D
## El tiro directo se pide en _input y se ejecuta en el frame de física: el
## rayo de puntería consulta el espacio de física, que solo es válido ahí.
var _direct_shot_queued: bool = false

## Personaje único compartido con el bot y el multiplayer futuro.
## Acá el controlador es el input de la PC; habla solo con esta API. Las refs
## internas (body, manos, aim, actor) viven en la escena del personaje. La
## pelota es la única ref de mundo que entra desde la cancha.

func _ready() -> void:
	left_mesh_material = char_rig.left_mesh.get_active_material(0)
	char_controlable.ball = basket_pupet
	if body != null:
		body.mouse_capture_toggle_requested.connect(_on_body_mouse_capture_toggle_requested)
	var camera := body.get_camera()
	if camera != null:
		camera.current = true

func _on_body_mouse_capture_toggle_requested() -> void:
	mouse_capture_toggle_requested.emit()

func _process(delta: float) -> void:
	if Input.is_action_pressed("action_1"):
		launch_gameplay_force += delta
		pressed_force.emit(launch_gameplay_force)

	if Input.is_action_just_released("action_1"):
		_launch_to_aim()
		launch_gameplay_force = 0.0

func _physics_process(_delta: float) -> void:
	if not _direct_shot_queued:
		return
	_direct_shot_queued = false
	_shoot_direct()

func get_player_camera() -> Camera3D:
	return body.get_camera()

func get_cam() -> Camera3D:
	return body.get_camera()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("action_2"):
		_right_click()

	if event.is_action_pressed("action_grab"):
		_toggle_possession()

	if event.is_action_pressed("action_4") and char_controlable:
		# Robo: el barrido sale hacia donde se apunta; hay que "pegarle" a la pelota.
		char_controlable.try_steal(char_rig.head.global_transform.basis * Vector3.FORWARD)

## Click derecho: si la pelota está libre la agarra; si ya la tenés, tiro directo.
func _right_click() -> void:
	if char_controlable == null:
		return
	if char_controlable.has_ball():
		_direct_shot_queued = true
	elif char_controlable.ball_is_free():
		_grab_ball()

## G: agarra la pelota si está libre; si la tenés, la suelta sin tirar.
func _toggle_possession() -> void:
	if char_controlable == null:
		return
	if char_controlable.has_ball():
		char_controlable.release_ball()
		left_mesh_material.albedo_color = Color.YELLOW_GREEN
	elif char_controlable.ball_is_free():
		_grab_ball()

## Tiro directo: instantáneo y plano, hacia el punto al que se apunta.
## Magnitud fija y cono de error gaussiano; sale recto y la gravedad después
## lo va bajando. Es el tiro corto (combinable con el salto).
## El oblicuo (click izquierdo con carga) es el tiro para lanzar lejos.
func _shoot_direct() -> void:
	if char_controlable == null or not char_controlable.has_ball():
		return
	left_mesh_material.albedo_color = Color.YELLOW_GREEN
	var position_to: Vector3 = _direct_shot_target()
	mesh_test.global_position = position_to
	mesh_test.visible = true
	char_controlable.shoot_direct(position_to, direct_shot_speed, direct_shot_spread_degrees)

## Punto objetivo del tiro directo: a dónde mira la cámara. Si el rayo no
## golpea nada, va a direct_shot_max_range en línea recta.
func _direct_shot_target() -> Vector3:
	var cam := body.get_camera()
	if cam == null:
		return char_rig.head.global_transform * (Vector3.FORWARD * direct_shot_max_range)
	var from := cam.global_position
	var dir := -cam.global_transform.basis.z
	var to := from + dir * direct_shot_max_range
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, to)
	if char_controlable.ball != null:
		query.exclude = [char_controlable.ball.get_rid()]
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return to
	return hit.position

func _launch_to_aim() -> void:
	if char_controlable == null or not char_controlable.has_ball():
		return
	launch_gameplay_force = minf(launch_gameplay_force, MAX_TIME_FORCE)
	left_mesh_material.albedo_color = Color.YELLOW_GREEN
	var calc_vec := Vector3.FORWARD * (2.5 + 6.66 * launch_gameplay_force)
	var position_to: Vector3 = char_rig.head.global_transform * calc_vec
	mesh_test.global_position = position_to
	mesh_test.visible = true
	char_controlable.shoot_to(position_to, 8.0)

func _grab_ball() -> void:
	if char_controlable == null:
		return
	if char_controlable.grab_ball():
		left_mesh_material.albedo_color = Color.BLUE
