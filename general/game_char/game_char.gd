extends Node3D
## Wrapper del personaje del jugador: traduce el input de la PC a la API de
## CharControlable. Regla de costura (BASKET_PLAN.md): el juego habla con este
## wrapper (get_player_camera(), get_cam()), nunca con los nodos internos del
## cuerpo del personaje.

signal pressed_force(gameplay_force: float)

const MAX_TIME_FORCE := 3.0

@export var basket_pupet: RigidBody3D

## cuerpo + controlador first-person del jugador (general/player/fpc)
@onready var body: FirstPersonController = $Body
## rig compartido y reemplazable: cuerpo, cabeza y manos (characters/base/base_char)
@onready var char_rig: BaseChar = $Body/BaseChar
## Componente de gameplay cableado dentro de game_char.tscn.
@onready var char_controlable: CharControlable = $CharControlable

var launch_gameplay_force: float = 0.0
var left_mesh_material: StandardMaterial3D

## Personaje único compartido con el bot y el multiplayer futuro.
## Acá el controlador es el input de la PC; habla solo con esta API. Las refs
## internas (body, manos, aim, actor) viven en la escena del personaje. La
## pelota es la única ref de mundo que entra desde la cancha.

func _ready() -> void:
	left_mesh_material = char_rig.left_mesh.get_active_material(0)
	char_controlable.ball = basket_pupet
	var camera := body.get_camera()
	if camera != null:
		camera.current = true

func _process(delta: float) -> void:
	if Input.is_action_pressed("action_1"):
		launch_gameplay_force += delta
		pressed_force.emit(launch_gameplay_force)

	if Input.is_action_just_released("action_1"):
		_launch_to_aim()
		launch_gameplay_force = 0.0

func get_player_camera() -> Camera3D:
	return body.get_camera()

func get_cam() -> Camera3D:
	return body.get_camera()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("action_2"):
		_grab_ball()

	if event.is_action_pressed("action_4") and char_controlable:
		# Robo: el barrido sale hacia donde se apunta; hay que "pegarle" a la pelota.
		char_controlable.try_steal(char_rig.head.global_transform.basis * Vector3.FORWARD)

func _launch_to_aim() -> void:
	if char_controlable == null or not char_controlable.has_ball():
		return
	launch_gameplay_force = minf(launch_gameplay_force, MAX_TIME_FORCE)
	left_mesh_material.albedo_color = Color.YELLOW_GREEN
	var calc_vec := Vector3.FORWARD * (2.5 + 6.66 * launch_gameplay_force)
	var position_to: Vector3 = char_rig.head.global_transform * calc_vec
	char_controlable.shoot_to(position_to, 8.0)

func _grab_ball() -> void:
	if char_controlable == null:
		return

	if char_controlable.ball_is_free():
		char_controlable.grab_ball()
		left_mesh_material.albedo_color = Color.BLUE
	else:
		char_controlable.release_ball()
		left_mesh_material.albedo_color = Color.YELLOW_GREEN
