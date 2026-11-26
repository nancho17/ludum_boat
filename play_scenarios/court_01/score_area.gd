extends Area3D
## Aro: este nodo es el detector INFERIOR; top_detector es el SUPERIOR.
## Canasta = la pelota entra por arriba y sale por abajo (docs/RULES.md).
## Al cruzar arranca una ventana publica: con la pelota dentro del detector
## superior el timer se pausa (sacada); al salir de ahi sigue. Timer en 0 = punto.

signal point_from_player(data:int)
signal point_from_bot(data:int)
signal window_update(time_left: float)

const POINTS := 15

@export var top_detector: Area3D
@export var ball: RigidBody3D
@export_range(0.5, 1.0, 0.05) var window_seconds := 0.75

var window_time_left := 0.0
var pending := false
var pending_scorer: Node = null
var armed := false
var in_upper := false
var in_lower := false

func _ready() -> void:
	body_entered.connect(_on_lower_entered)
	body_exited.connect(_on_lower_exited)
	if top_detector:
		top_detector.body_entered.connect(_on_upper_entered)
		top_detector.body_exited.connect(_on_upper_exited)

func _physics_process(delta: float) -> void:
	if not pending or in_upper:
		return
	window_time_left = maxf(window_time_left - delta, 0.0)
	window_update.emit(window_time_left)
	if window_time_left <= 0.0:
		_confirm_point()

func _on_upper_entered(body: Node3D) -> void:
	if body != ball:
		return
	in_upper = true
	if not in_lower:
		armed = true

func _on_upper_exited(body: Node3D) -> void:
	if body != ball:
		return
	in_upper = false
	if not in_lower:
		armed = false

func _on_lower_entered(body: Node3D) -> void:
	if body != ball:
		return
	in_lower = true

func _on_lower_exited(body: Node3D) -> void:
	if body != ball:
		return
	in_lower = false
	# Un rebote que sube por el inferior no es canasta: hay que salir por abajo.
	var exited_below := ball.global_position.y < global_position.y
	if armed and exited_below:
		_start_window(ball.get("last_touched_by"))
	armed = false

func _start_window(scorer: Node) -> void:
	pending = true
	pending_scorer = scorer
	window_time_left = window_seconds
	window_update.emit(window_time_left)

func _confirm_point() -> void:
	pending = false
	if pending_scorer != null and pending_scorer.is_in_group("bot"):
		point_from_bot.emit(POINTS)
	else:
		point_from_player.emit(POINTS)
	pending_scorer = null
