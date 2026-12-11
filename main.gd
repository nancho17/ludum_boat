extends Node
## Basket Multi — flujo de pantallas: menu -> play -> summary.
## Prohibido bootear la cancha directo: siempre se entra por aca.

const menu_scene: PackedScene = preload("res://main_menu/main_menu.tscn")
const play_scene: PackedScene = preload("res://play_scenarios/court_proto_01/court_proto_01.tscn")
const summary_scene: PackedScene = preload("res://general/summary/summary_view.tscn")

var root : Node = null
var current_screen : BaseView.screens = BaseView.screens.menu
var current_screen_node : BaseView = null
var is_changing_screen := false
## Modo de mouse vigente administrado exclusivamente por main.gd.
var mouse_mode : Input.MouseMode = Input.MOUSE_MODE_VISIBLE

## Datos que viajan entre pantallas (score, best, etc.)
var game_data : Dictionary = {}

@onready var screen_scenes : Dictionary = {
	BaseView.screens.menu: menu_scene,
	BaseView.screens.play: play_scene,
	BaseView.screens.summary: summary_scene,
	}

func _ready() -> void:
	root = self
	TranslationServer.set_locale("en")
	game_data = {"score": 0, "best": ScoreStore.get_best()}
	_apply_screen_mouse_mode(BaseView.screens.menu)

	var new_screen_node : BaseView = screen_scenes[BaseView.screens.menu].instantiate()
	await add_new_screen(new_screen_node, BaseView.screens.menu)
	is_changing_screen = false

func change_screen(new_screen: BaseView.screens) -> void:
	if is_changing_screen:
		return
	is_changing_screen = true
	# Al iniciar cualquier transicion liberamos el mouse antes de los await:
	# ninguna pantalla saliente ni cambio intermedio puede dejarlo capturado.
	_set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var new_screen_node : BaseView = screen_scenes[new_screen].instantiate()
	await load_new_screen(new_screen_node, new_screen)
	is_changing_screen = false

func hide_old_screen() -> void:
	_set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	var old_screen_node : BaseView = current_screen_node
	if old_screen_node == null:
		return

	old_screen_node.call_deferred("prepare_to_hide")
	await old_screen_node.did_prepare_to_hide

	old_screen_node.call_deferred("base_hide")
	await old_screen_node.did_hide

	old_screen_node.queue_free()

func add_new_screen(new_screen_node: BaseView, new_screen: BaseView.screens) -> void:
	# Los datos llegan antes de que la pantalla entre al arbol: asi _ready los ve.
	new_screen_node.set_data_from_main(game_data)
	root.add_child(new_screen_node)

	new_screen_node.base_change_screen_signal.connect(change_screen)
	new_screen_node.data_from_stage.connect(save_data_from_stage)
	new_screen_node.get_data_from_main.connect(set_data_to_stage)
	new_screen_node.mouse_capture_toggle_requested.connect(_on_mouse_capture_toggle_requested)

	new_screen_node.call_deferred("prepare_to_show")
	await new_screen_node.did_prepare_to_show

	new_screen_node.call_deferred("base_show")
	await new_screen_node.did_show

	current_screen = new_screen
	current_screen_node = new_screen_node
	_apply_screen_mouse_mode(new_screen)
	set_data_to_stage()

func load_new_screen(new_screen_node: BaseView, new_screen: BaseView.screens) -> void:
	await hide_old_screen()
	await add_new_screen(new_screen_node, new_screen)

func set_data_to_stage() -> void:
	current_screen_node.set_data_from_main(game_data)

func save_data_from_stage(data: Dictionary) -> void:
	game_data = data

func _apply_screen_mouse_mode(screen: BaseView.screens) -> void:
	match screen:
		BaseView.screens.play:
			_set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
		_:
			_set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_mouse_capture_toggle_requested() -> void:
	if is_changing_screen or current_screen != BaseView.screens.play:
		return
	if mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	else:
		_set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _set_mouse_mode(mode: Input.MouseMode) -> void:
	mouse_mode = mode
	Input.mouse_mode = mode
