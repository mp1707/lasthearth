extends DayNightState
class_name NightState

func enter(_data: Dictionary = {}) -> void:
	var controller: Node = _controller()
	if controller == null:
		return
	controller.enter_night()
