extends Area2D
class_name BuildSlot

signal clicked(slot: BuildSlot)
signal interacted(slot: BuildSlot)
signal occupancy_changed(slot: BuildSlot)

enum SlotState {
	EMPTY,
	OCCUPIED,
}

@export var slot_id: StringName
@export var highlight_visible_in_day: bool = true
@export var empty_sprite_path: NodePath = ^"EmptySprite"
@export var occupied_sprite_path: NodePath = ^"OccupiedSprite"
@export var highlight_sprite_path: NodePath = ^"HighlightSprite"
@export var accepted_body_group: StringName = &"hero"
@export var interact_action: StringName = &"interact"

var state: SlotState = SlotState.EMPTY:
	set(value):
		if state == value:
			return
		state = value
		_refresh_visuals()
		occupancy_changed.emit(self)

var current_tower: Node2D
var current_level: int = 0
var _highlight_enabled: bool = true
var _interacting_bodies: Array[Node2D] = []

@onready var empty_sprite: CanvasItem = get_node_or_null(empty_sprite_path) as CanvasItem
@onready var occupied_sprite: CanvasItem = get_node_or_null(occupied_sprite_path) as CanvasItem
@onready var highlight_sprite: CanvasItem = get_node_or_null(highlight_sprite_path) as CanvasItem

func _ready() -> void:
	add_to_group("build_slot")
	input_pickable = true
	input_event.connect(_on_input_event)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	_refresh_visuals()

func _unhandled_input(event: InputEvent) -> void:
	if _interacting_bodies.is_empty():
		return
	if not event.is_action_pressed(interact_action):
		return

	interacted.emit(self)
	get_viewport().set_input_as_handled()

func place(tower_data: TowerData, level: int = 1) -> Node2D:
	if state == SlotState.OCCUPIED:
		push_warning("BuildSlot '%s' ist bereits belegt." % _debug_name())
		return current_tower
	if tower_data == null:
		push_warning("BuildSlot '%s' kann keinen null TowerData platzieren." % _debug_name())
		return null
	if tower_data.tower_scene == null:
		push_warning("TowerData '%s' hat keine tower_scene." % String(tower_data.id))
		return null

	var tower: Node2D = tower_data.tower_scene.instantiate() as Node2D
	if tower == null:
		push_warning("TowerData '%s' tower_scene ist kein Node2D." % String(tower_data.id))
		return null

	add_child(tower)
	tower.position = Vector2.ZERO
	current_tower = tower
	current_level = maxi(1, level)
	if tower.has_method("configure"):
		tower.call("configure", tower_data, current_level)
	state = SlotState.OCCUPIED

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.tower_placed.emit(self, tower)

	return tower

func remove() -> Node2D:
	if current_tower == null:
		state = SlotState.EMPTY
		current_level = 0
		return null

	var removed_tower: Node2D = current_tower
	current_tower = null
	current_level = 0
	state = SlotState.EMPTY
	removed_tower.queue_free()
	return removed_tower

func upgrade() -> void:
	if state != SlotState.OCCUPIED:
		push_warning("BuildSlot '%s' kann nicht ohne Turm upgraden." % _debug_name())
		return

	if current_tower != null and current_tower.has_method("upgrade"):
		current_tower.call("upgrade")
		current_level = int(current_tower.get("level"))
	else:
		current_level += 1

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.tower_upgraded.emit(self, current_level)

func set_highlight_enabled(enabled: bool) -> void:
	_highlight_enabled = enabled
	_refresh_visuals()

func is_empty() -> bool:
	return state == SlotState.EMPTY

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	var mouse_event: InputEventMouseButton = event as InputEventMouseButton
	if mouse_event == null:
		return
	if mouse_event.button_index != MOUSE_BUTTON_LEFT or not mouse_event.pressed:
		return

	clicked.emit(self)

func _on_body_entered(body: Node2D) -> void:
	if not _accepts_body(body):
		return
	if not _interacting_bodies.has(body):
		_interacting_bodies.append(body)

func _on_body_exited(body: Node2D) -> void:
	_interacting_bodies.erase(body)

func _accepts_body(body: Node2D) -> bool:
	if body == null:
		return false
	if accepted_body_group.is_empty():
		return true
	return body.is_in_group(accepted_body_group)

func _refresh_visuals() -> void:
	if empty_sprite != null:
		empty_sprite.visible = state == SlotState.EMPTY
	if occupied_sprite != null:
		occupied_sprite.visible = state == SlotState.OCCUPIED
	if highlight_sprite != null:
		highlight_sprite.visible = highlight_visible_in_day and _highlight_enabled

func _debug_name() -> String:
	if not slot_id.is_empty():
		return String(slot_id)
	return name
