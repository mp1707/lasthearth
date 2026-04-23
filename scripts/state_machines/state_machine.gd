extends Node
class_name StateMachine

signal state_changed(previous_state: StringName, new_state: StringName)

@export var initial_state_node: NodePath

var current_state: State
var _states: Dictionary[StringName, State] = {}

func _ready() -> void:
	for child: Node in get_children():
		var state: State = child as State
		if state == null:
			continue
		_states[StringName(state.name)] = state
		state.machine = self
		state.transition_requested.connect(_on_state_transition_requested)

	if _states.is_empty():
		return

	var start_name: StringName = _resolve_initial_state_name()
	current_state = _states.get(start_name, null)
	if current_state == null:
		return
	current_state.enter()

func _unhandled_input(event: InputEvent) -> void:
	if current_state != null:
		current_state.handle_input(event)

func _process(delta: float) -> void:
	if current_state != null:
		current_state.update(delta)

func _physics_process(delta: float) -> void:
	if current_state != null:
		current_state.physics_update(delta)

func transition_to(target_state: StringName, data: Dictionary = {}) -> bool:
	var next: State = _states.get(target_state, null)
	if next == null:
		push_warning("StateMachine: unknown state '%s'" % String(target_state))
		return false
	if next == current_state:
		return false

	var previous_name: StringName = current_state.name if current_state != null else StringName()
	if current_state != null:
		current_state.exit()

	current_state = next
	current_state.enter(data)
	state_changed.emit(previous_name, StringName(current_state.name))
	return true

func has_state(state_name: StringName) -> bool:
	return _states.has(state_name)

func _on_state_transition_requested(target_state: StringName, data: Dictionary) -> void:
	transition_to(target_state, data)

func _resolve_initial_state_name() -> StringName:
	if initial_state_node.is_empty():
		return StringName(_states.keys()[0])

	var node: Node = get_node_or_null(initial_state_node)
	if node == null:
		push_warning("StateMachine: initial_state_node nicht gefunden.")
		return StringName(_states.keys()[0])

	return StringName(node.name)
