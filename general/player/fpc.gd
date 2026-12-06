extends CharacterBody3D
class_name FirstPersonController
## Controlador first-person propio de Basket Multi (reemplaza addons/fpc/).
## Alcance lean: caminar (WASD), mirar (mouse) y saltar. Sin crouch, headbob,
## animaciones ni panel de debug.
##
## Costura (BASKET_PLAN.md): el juego habla con el wrapper
## general/game_char/game_char.gd, nunca con los nodos internos del cuerpo.
## Este controlador expone get_head() y get_camera() para que el wrapper
## apunte sin tocar el árbol.

@export_group("Movimiento")
## velocidad de caminata (m/s)
@export var base_speed: float = 3.0
## impulso vertical del salto (m/s)
@export var jump_velocity: float = 4.5
## qué tan rápido se alcanza la velocidad objetivo
@export var acceleration: float = 10.0

@export_group("Cámara")
## grados de rotación por píxel de mouse
@export var mouse_sensitivity: float = 0.1
## límite de cabeceo vertical (grados)
@export var max_pitch_degrees: float = 90.0

@export_group("Nodos")
## cabeza: rota con el mouse; si es null rota el body
@export var head: Node3D
## cámara de juego
@export var camera: Camera3D

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	# La rotación inicial del body vive en la cabeza: el body queda a eje cero.
	if head != null:
		head.rotation.y = rotation.y
	rotation.y = 0.0

func get_head() -> Node3D:
	return head

func get_camera() -> Camera3D:
	return camera

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.relative)
	elif event.is_action_pressed(&"ui_cancel"):
		_toggle_mouse_capture()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	if Input.is_action_just_pressed(&"ui_accept") and is_on_floor():
		velocity.y = jump_velocity

	var input_dir := Input.get_vector(&"cs_left", &"cs_right", &"cs_forward", &"cs_backward")
	var yaw: float = head.rotation.y if head != null else rotation.y
	var direction := input_dir.rotated(-yaw)
	velocity.x = lerpf(velocity.x, direction.x * base_speed, acceleration * delta)
	velocity.z = lerpf(velocity.z, direction.y * base_speed, acceleration * delta)
	move_and_slide()

func _look(relative: Vector2) -> void:
	if head == null:
		return
	head.rotation_degrees.y -= relative.x * mouse_sensitivity
	head.rotation_degrees.x = clampf(
		head.rotation_degrees.x - relative.y * mouse_sensitivity,
		-max_pitch_degrees, max_pitch_degrees)

func _toggle_mouse_capture() -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
