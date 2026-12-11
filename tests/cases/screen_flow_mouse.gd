extends RefCounted
## Caso: main.gd administra las pantallas y es el único dueño de la captura del mouse.
##   menu -> visible
##   play -> capturado (Escape solicita toggle por señal hasta main)
##   fin de timer -> summary con mouse visible y botones operativos
##   summary -> play again (capturado) -> summary (visible) -> menu (visible)

const NAME := &"screen_flow_mouse"
const MAX_FRAMES := 120

func run(h) -> void:
	var main: Node = h.load_scenario("res://main.tscn")
	h.expect(main != null, "no se pudo cargar main.tscn")
	if h.failed:
		return

	# --- Arranque en menu: mouse visible -----------------------------------
	await h.pump(4)
	h.expect(main.current_screen == BaseView.screens.menu,
		"main no arrancó en menu (screen=%s)" % str(main.current_screen))
	h.expect(main.mouse_mode == Input.MOUSE_MODE_VISIBLE,
		"menu arrancó con el mouse capturado")

	# --- Menu -> Play (botón Play): mouse capturado ------------------------
	var menu_node: Node = main.current_screen_node
	h.expect(menu_node != null and menu_node.get("play_button") != null,
		"menu sin play_button")
	if h.failed:
		return
	menu_node.play_button.pressed.emit()
	await h.pump(6)
	h.expect(main.current_screen == BaseView.screens.play,
		"PlayButton no llevó a la pantalla play")
	h.expect(main.mouse_mode == Input.MOUSE_MODE_CAPTURED,
		"entrar a play no capturó el mouse")

	# --- Escape en play: FPC solicita toggle por señal y main libera -------
	h.press(&"ui_cancel")
	await h.pump(2)
	h.release(&"ui_cancel")
	await h.pump(2)
	h.expect(main.mouse_mode == Input.MOUSE_MODE_VISIBLE,
		"Escape en play no liberó el mouse vía señal a main")

	# --- Escape de nuevo en play: main vuelve a capturar -------------------
	h.press(&"ui_cancel")
	await h.pump(2)
	h.release(&"ui_cancel")
	await h.pump(2)
	h.expect(main.mouse_mode == Input.MOUSE_MODE_CAPTURED,
		"segundo Escape en play no volvió a capturar el mouse")

	# --- Termina el timer del partido: pasa a summary y libera el mouse ----
	var court_node: Node = main.current_screen_node
	h.expect(court_node != null, "play sin current_screen_node")
	if h.failed:
		return
	court_node.match_time = 0.001
	await h.pump(6)
	h.expect(main.current_screen == BaseView.screens.summary,
		"el fin del timer no llevó a summary")
	h.expect(main.mouse_mode == Input.MOUSE_MODE_VISIBLE,
		"al terminar el timer el mouse quedó capturado en summary")

	# --- Escape en summary: NO debe recapturar el mouse --------------------
	h.press(&"ui_cancel")
	await h.pump(2)
	h.release(&"ui_cancel")
	await h.pump(2)
	h.expect(main.mouse_mode == Input.MOUSE_MODE_VISIBLE,
		"Escape en summary recapturó el mouse")

	# --- Summary -> Play again: recaptura; timer -> Summary -> Menu --------
	var summary_node: Node = main.current_screen_node
	h.expect(summary_node != null and summary_node.get("play_again_button") != null,
		"summary sin play_again_button")
	if h.failed:
		return
	summary_node.play_again_button.pressed.emit()
	await h.pump(6)
	h.expect(main.current_screen == BaseView.screens.play,
		"PlayAgainButton no volvió a play")
	h.expect(main.mouse_mode == Input.MOUSE_MODE_CAPTURED,
		"Play again no volvió a capturar el mouse")

	main.current_screen_node.match_time = 0.001
	await h.pump(6)
	h.expect(main.current_screen == BaseView.screens.summary,
		"el segundo fin de timer no llevó a summary")
	h.expect(main.mouse_mode == Input.MOUSE_MODE_VISIBLE,
		"el segundo summary dejó el mouse capturado")

	main.current_screen_node.menu_button.pressed.emit()
	await h.pump(6)
	h.expect(main.current_screen == BaseView.screens.menu,
		"MenuButton no volvió al menú principal")
	h.expect(main.mouse_mode == Input.MOUSE_MODE_VISIBLE,
		"volver al menú principal dejó el mouse capturado")
