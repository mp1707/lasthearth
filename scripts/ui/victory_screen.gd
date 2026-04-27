extends CanvasLayer
class_name VictoryScreen

@onready var restart_button: Button = %RestartButton

func _ready() -> void:
	restart_button.pressed.connect(_on_restart_pressed)
	restart_button.grab_focus()

func _on_restart_pressed() -> void:
	var router: SceneRouter = get_node_or_null("/root/SceneRouterSingleton") as SceneRouter
	if router == null:
		return
	router.goto(&"game")
