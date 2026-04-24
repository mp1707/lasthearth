extends DayNightState
class_name GameOverState

func enter(data: Dictionary = {}) -> void:
	var controller: Node = _controller()
	if controller == null:
		return

	var reason: StringName = data.get("reason", &"defeat") as StringName
	controller.enter_game_over(reason)
