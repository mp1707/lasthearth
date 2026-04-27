extends CanvasLayer
class_name GameOverScreen

@onready var reason_label: Label = %ReasonLabel
@onready var restart_button: Button = %RestartButton

func _ready() -> void:
	reason_label.text = _reason_text()
	restart_button.pressed.connect(_on_restart_pressed)
	restart_button.grab_focus()

func _reason_text() -> String:
	var game_state: GameState = get_node_or_null("/root/GameStateSingleton") as GameState
	if game_state == null:
		return "Verteidigung gefallen"

	match game_state.game_over_reason:
		&"hero_died":
			return "Held gefallen"
		&"house_destroyed":
			return "Haus zerstört"
		_:
			return "Verteidigung gefallen"

func _on_restart_pressed() -> void:
	var router: SceneRouter = get_node_or_null("/root/SceneRouterSingleton") as SceneRouter
	if router == null:
		return
	router.goto(&"game")
