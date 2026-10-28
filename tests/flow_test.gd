extends SceneTree
## Smoke test del flujo de Basket Multi: menu -> play -> timeout -> summary -> replay -> menu.
## Uso: godot --headless --path . -s res://tests/flow_test.gd

var main : Node = null
var failures : Array = []

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	change_scene_to_file("res://main.tscn")
	await process_frame
	await process_frame
	main = current_scene
	check(main != null, "main.tscn instanciado")
	if main == null:
		_report()
		return

	# 1. Arranca en el menu
	check(main.current_screen == BaseView.screens.menu, "arranca en menu")
	check(main.get_child_count() == 1, "solo el menu esta en el arbol")

	# 2. Play -> cancha
	press_current("CanvasLayer/MarginContainer/Vbox/VBoxContainer/PlayButton")
	await _wait(10)
	check(main.current_screen == BaseView.screens.play, "Play lleva a la cancha")
	check(main.get_child_count() == 1, "la pantalla vieja se libero")
	var court : Node = main.current_screen_node
	check(court != null and court.has_method("finish_match"), "la cancha esta viva")

	# 3. Timeout -> resumen
	if court and court.has_method("finish_match"):
		court.match_time = 0.05
		await _wait(15)
	check(main.current_screen == BaseView.screens.summary, "el timeout lleva al resumen")
	var summary : Node = main.current_screen_node
	if summary:
		var score_label : Label = summary.get_node_or_null("CanvasLayer/Center/VBox/ScoreLabel")
		check(score_label != null and score_label.text == "Score: 0", "el resumen muestra el score")

	# 4. Replay -> cancha de nuevo
	press_current("CanvasLayer/Center/VBox/PlayAgainButton")
	await _wait(10)
	check(main.current_screen == BaseView.screens.play, "Play again vuelve a la cancha")

	# 5. Volver al menu
	main.change_screen(BaseView.screens.summary)
	await _wait(10)
	press_current("CanvasLayer/Center/VBox/MenuButton")
	await _wait(10)
	check(main.current_screen == BaseView.screens.menu, "Main menu vuelve al menu")
	check(main.get_child_count() == 1, "no quedan pantallas colgadas")

	_report()

## Presiona un boton de la pantalla actual
func press_current(path : String) -> void:
	var screen : Node = main.current_screen_node
	if screen == null:
		failures.append("no hay pantalla actual para " + path)
		return
	var target : Button = screen.get_node_or_null(path)
	if target == null:
		failures.append("no existe el boton " + path)
		return
	target.pressed.emit()

func _wait(frames : int) -> void:
	for i in frames:
		await process_frame

func check(condition : bool, what : String) -> void:
	if condition:
		print("OK   " + what)
	else:
		failures.append(what)
		print("FAIL " + what)

func _report() -> void:
	print("----")
	if failures.is_empty():
		print("FLOW TESTS PASSED")
		quit(0)
	else:
		print("FLOW TESTS FAILED: " + ", ".join(failures))
		quit(1)
