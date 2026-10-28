extends Node3D

class_name BaseView

## Pantalla base del flujo: menu -> play -> summary.
## Todo lo que se muestra como "pantalla" hereda de aca y pide cambios con go_to().

enum screens {menu, play, summary}

signal did_prepare_to_hide
signal did_hide
signal did_prepare_to_show
signal did_show

signal base_change_screen_signal(index:screens)
signal data_from_stage(data:Dictionary)
signal get_data_from_main()

var duration := 1.0

## Datos que main.gd pasa a la pantalla (score, best, etc.)
var stage_game_data : Dictionary

func set_data_from_main(data:Dictionary) -> void:
	stage_game_data = data

## Pide a main.gd que cambie de pantalla.
func go_to(screen: screens) -> void:
	base_change_screen_signal.emit(screen)

func prepare_to_hide() -> void:
	did_prepare_to_hide.emit()

func base_hide() -> void:
	did_hide.emit()

func prepare_to_show() -> void:
	did_prepare_to_show.emit()

func base_show() -> void:
	did_show.emit()
