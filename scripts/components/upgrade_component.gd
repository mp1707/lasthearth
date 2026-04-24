extends Node
class_name UpgradeComponent

signal level_changed(new_level: int)

@export var level: int = 1

func set_level(value: int) -> void:
	var new_level: int = maxi(1, value)
	if level == new_level:
		return
	level = new_level
	level_changed.emit(level)

func upgrade() -> int:
	set_level(level + 1)
	return level
