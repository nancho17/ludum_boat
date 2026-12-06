extends Node
## Basket Multi — flujo de pantallas: menu -> play -> summary.
## Prohibido bootear la cancha directo: siempre se entra por aca.

const menu_scene: PackedScene = preload("res://main_menu/main_menu.tscn")
const play_scene: PackedScene = preload("res://play_scenarios/court_01/court_01.tscn")
const summary_scene: PackedScene = preload("res://general/summary/summary_view.tscn")

var root : Node = null
var current_screen : BaseView.screens = BaseView.screens.menu
var current_screen_node : BaseView = null
var is_changing_screen := false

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

	var new_screen_node : BaseView = screen_scenes[BaseView.screens.menu].instantiate()
	await add_new_screen(new_screen_node, BaseView.screens.menu)
	is_changing_screen = false

func change_screen(new_screen: BaseView.screens) -> void:
	if is_changing_screen:
		return
	is_changing_screen = true
	var new_screen_node : BaseView = screen_scenes[new_screen].instantiate()
	await load_new_screen(new_screen_node, new_screen)
	is_changing_screen = false

func hide_old_screen() -> void:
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

	new_screen_node.call_deferred("prepare_to_show")
	await new_screen_node.did_prepare_to_show

	new_screen_node.call_deferred("base_show")
	await new_screen_node.did_show

	current_screen = new_screen
	current_screen_node = new_screen_node
	set_data_to_stage()

func load_new_screen(new_screen_node: BaseView, new_screen: BaseView.screens) -> void:
	await hide_old_screen()
	await add_new_screen(new_screen_node, new_screen)

func set_data_to_stage() -> void:
	current_screen_node.set_data_from_main(game_data)

func save_data_from_stage(data: Dictionary) -> void:
	game_data = data
