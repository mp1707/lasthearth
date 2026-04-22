extends Node
class_name State

signal transition_requested(target_state: StringName, data: Dictionary)

var machine: StateMachine

func enter(_data: Dictionary = {}) -> void:
	pass

func exit() -> void:
	pass

func handle_input(_event: InputEvent) -> void:
	pass

func update(_delta: float) -> void:
	pass

func physics_update(_delta: float) -> void:
	pass

func request_transition(target_state: StringName, data: Dictionary = {}) -> void:
	transition_requested.emit(target_state, data)
