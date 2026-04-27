extends Node
class_name GameState

enum Phase {
	DAY,
	NIGHT,
}

signal phase_changed(new_phase: Phase)
signal night_changed(new_night: int)
signal game_over_changed(new_value: bool)
signal game_over_reason_changed(new_reason: StringName)

var current_night: int = 1
var phase: Phase = Phase.DAY:
	set(value):
		if phase == value:
			return
		phase = value
		phase_changed.emit(phase)
var is_game_over: bool = false:
	set(value):
		if is_game_over == value:
			return
		is_game_over = value
		game_over_changed.emit(is_game_over)
var game_over_reason: StringName = StringName():
	set(value):
		if game_over_reason == value:
			return
		game_over_reason = value
		game_over_reason_changed.emit(game_over_reason)

func _ready() -> void:
	var bus: Node = get_node_or_null("/root/EventBus")
	if bus == null:
		return
	if bus.has_signal("hero_died"):
		bus.hero_died.connect(_on_hero_or_house_died)
	if bus.has_signal("house_destroyed"):
		bus.house_destroyed.connect(_on_hero_or_house_died)

func set_night(value: int) -> void:
	if current_night == value:
		return
	current_night = value
	night_changed.emit(current_night)

func reset_run() -> void:
	current_night = 1
	night_changed.emit(current_night)
	phase = Phase.DAY
	is_game_over = false
	game_over_reason = StringName()

func set_game_over(reason: StringName) -> void:
	game_over_reason = reason
	is_game_over = true

func _on_hero_or_house_died() -> void:
	set_game_over(&"defeat")
