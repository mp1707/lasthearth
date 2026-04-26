extends Node
class_name SlotManager

signal slot_clicked(slot: BuildSlot)

@export var slot_parent_path: NodePath
@export var auto_collect_group: StringName = &"build_slot"
@export var day_highlight_enabled: bool = true

var slots: Array[BuildSlot] = []
var selected_slot: BuildSlot

func _ready() -> void:
	_collect_slots()
	_connect_game_state()
	_apply_phase_highlights()

func register_slot(slot: BuildSlot) -> void:
	if slot == null or slots.has(slot):
		return

	slots.append(slot)
	if not slot.clicked.is_connected(_on_slot_clicked):
		slot.clicked.connect(_on_slot_clicked)
	if not slot.interacted.is_connected(_on_slot_interacted):
		slot.interacted.connect(_on_slot_interacted)
	slot.set_highlight_enabled(_is_day_phase())

func get_empty_slots() -> Array[BuildSlot]:
	var empty_slots: Array[BuildSlot] = []
	for slot: BuildSlot in slots:
		if slot.is_empty():
			empty_slots.append(slot)
	return empty_slots

func place(slot: BuildSlot, tower_data: TowerData, level: int = 1) -> Node2D:
	if slot == null:
		push_warning("SlotManager: Kein Slot fuer Platzierung uebergeben.")
		return null
	if not slots.has(slot):
		register_slot(slot)
	return slot.place(tower_data, level)

func clear_selection() -> void:
	selected_slot = null

func set_slot_highlights(enabled: bool) -> void:
	for slot: BuildSlot in slots:
		slot.set_highlight_enabled(enabled)

func _collect_slots() -> void:
	slots.clear()

	var parent_node: Node = get_node_or_null(slot_parent_path) if not slot_parent_path.is_empty() else get_parent()
	if parent_node != null:
		_collect_slots_recursive(parent_node)

	if slots.is_empty():
		for node: Node in get_tree().get_nodes_in_group(auto_collect_group):
			register_slot(node as BuildSlot)

func _collect_slots_recursive(node: Node) -> void:
	for child: Node in node.get_children():
		var slot: BuildSlot = child as BuildSlot
		if slot != null:
			register_slot(slot)
		_collect_slots_recursive(child)

func _connect_game_state() -> void:
	if not has_node("/root/GameStateSingleton"):
		return

	var game_state: GameState = get_node("/root/GameStateSingleton")
	if not game_state.phase_changed.is_connected(_on_phase_changed):
		game_state.phase_changed.connect(_on_phase_changed)

func _on_slot_clicked(slot: BuildSlot) -> void:
	_select_slot(slot)

func _on_slot_interacted(slot: BuildSlot) -> void:
	_select_slot(slot)

func _select_slot(slot: BuildSlot) -> void:
	if not _is_day_phase():
		return

	selected_slot = slot
	print("slot %s selected" % slot.name)
	slot_clicked.emit(slot)

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.slot_selected.emit(slot)

func _on_phase_changed(_new_phase: GameState.Phase) -> void:
	_apply_phase_highlights()

func _apply_phase_highlights() -> void:
	set_slot_highlights(day_highlight_enabled and _is_day_phase())

func _is_day_phase() -> bool:
	if not has_node("/root/GameStateSingleton"):
		return true

	var game_state: GameState = get_node("/root/GameStateSingleton")
	return game_state.phase == GameState.Phase.DAY
