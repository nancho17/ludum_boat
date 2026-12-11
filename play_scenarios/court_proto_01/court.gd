extends BaseView
## Court 01 — escena de juego de Basket Multi.
##
## B1 (hoy): timer 2:00, score del jugador, salida al resumen, camara libre.
## B4 (sabado): bot 3-estados (chase -> grab -> shoot) + streak en el HUD.

const MATCH_SECONDS := 120.0

@export var camera_3d_2: Camera3D
@export var ball: RigidBody3D
@export var ball_spawn: Marker3D
@onready var camera_3d_3: Camera3D = $Camera3D3
@onready var camera_3d_4: Camera3D = $Camera3D4
@onready var camera_3d_5: Camera3D = $Camera3D5

@export var score_area: Area3D
@export var game_char: Node3D

@onready var label_points_a: Label = $CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/HBoxContainer/LabelPointsA
@onready var label_points_b: Label = $CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/HBoxContainer/HBoxContainer/LabelPointsB
@onready var progress_bar: ProgressBar = $CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/PlayaGui/ProgressBar
@onready var timer_label: Label = $CanvasLayer/PanelContainer/MarginContainer/VBoxContainer/TimerLabel

var cameras : Array = []
var cameras_qty : int = 0
var current_int : int = 0
var flag_tool : bool = false

var player_score : int = 0
var bot_score : int = 0
var player_a_launched_force : float = 0.0

var match_time : float = MATCH_SECONDS
var match_over : bool = false

func _ready() -> void:
	cameras = [
		game_char.get_cam(),
		camera_3d_2,
		camera_3d_5,
		camera_3d_4,
		camera_3d_3,
		]
	cameras = cameras.filter(func(c): return c != null)
	cameras_qty = cameras.size()

	if score_area:
		score_area.point_from_player.connect(on_point_scored)
		score_area.point_from_bot.connect(on_bot_scored)
	game_char.pressed_force.connect(player_interaction)
	if game_char.has_signal(&"mouse_capture_toggle_requested"):
		game_char.mouse_capture_toggle_requested.connect(request_mouse_capture_toggle)

	set_gui()
	set_timer_label()

func _process(delta: float) -> void:
	if match_over:
		return
	match_time = maxf(match_time - delta, 0.0)
	set_timer_label()
	if match_time <= 0.0:
		finish_match()

func on_point_scored(points: int) -> void:
	print("someone score ", points)
	player_score += points
	set_gui()

func on_bot_scored(points: int) -> void:
	bot_score += points
	set_gui()

## Sin llamadores hoy: al anotar la pelota queda en juego (docs/RULES.md). Para out-of-bounds.
func _reset_ball() -> void:
	if ball == null or ball_spawn == null:
		return
	ball.is_linked = false
	ball.linear_velocity = Vector3.ZERO
	ball.angular_velocity = Vector3.ZERO
	ball.global_position = ball_spawn.global_position

func player_interaction(data: float) -> void:
	player_a_launched_force = data
	if progress_bar:
		progress_bar.value = data

func set_gui() -> void:
	label_points_a.text = String.num(player_score)
	label_points_b.text = String.num(bot_score)

func set_timer_label() -> void:
	var minutes := int(match_time) / 60
	var seconds := int(match_time) % 60
	timer_label.text = "%d:%02d" % [minutes, seconds]

## Se acabo el tiempo: pasa el score al resumen y cambia de pantalla.
func finish_match() -> void:
	match_over = true
	var best := ScoreStore.register_score(player_score)
	data_from_stage.emit({"score": player_score, "best": best})
	go_to(screens.summary)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("camera_change") and cameras_qty > 1:
		current_int = posmod(current_int + 1, cameras_qty)
		cameras[current_int].current = true
