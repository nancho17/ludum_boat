extends BaseView
## Menu principal de Basket Multi.

@onready var play_button: Button = $CanvasLayer/MarginContainer/Vbox/VBoxContainer/PlayButton
@onready var quit_button: Button = $CanvasLayer/MarginContainer/Vbox/VBoxContainer/QuitButton

func _ready() -> void:
	play_button.pressed.connect(_on_play)
	quit_button.pressed.connect(_on_quit)

func _on_play() -> void:
	go_to(screens.play)

func _on_quit() -> void:
	get_tree().quit()
