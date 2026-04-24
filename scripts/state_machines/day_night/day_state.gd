extends DayNightState
class_name DayState

func enter(_data: Dictionary = {}) -> void:
	var controller: Node = _controller()
	if controller == null:
		return
	controller.enter_day()
