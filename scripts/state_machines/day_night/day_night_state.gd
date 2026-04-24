extends State
class_name DayNightState

func _controller() -> Node:
	if machine == null:
		return null
	return machine.get_parent()
