extends BaseView
## Pantalla final del partido: score, record y botones.

@onready var title_label: Label = $CanvasLayer/Center/VBox/TitleLabel
@onready var score_label: Label = $CanvasLayer/Center/VBox/ScoreLabel
@onready var best_label: Label = $CanvasLayer/Center/VBox/BestLabel
@onready var play_again_button: Button = $CanvasLayer/Center/VBox/PlayAgainButton
@onready var menu_button: Button = $CanvasLayer/Center/VBox/MenuButton

func _ready() -> void:
	var score := int(stage_game_data.get("score", 0))
	var best := int(stage_game_data.get("best", 0))

	score_label.text = "Score: %d" % score
	best_label.text = "Best: %d" % best

	play_again_button.pressed.connect(_on_play_again)
	menu_button.pressed.connect(_on_menu)

func _on_play_again() -> void:
	go_to(screens.play)

func _on_menu() -> void:
	go_to(screens.menu)
