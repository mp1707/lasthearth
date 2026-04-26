extends Node2D
class_name TowerPlacementGhost

@export var radius: float = 12.0
@export var target_path: NodePath = ^"../Hero"
@export var placement_distance: float = 34.0
@export var fill_color: Color = Color(0.6, 0.9, 1.0, 0.28)
@export var outline_color: Color = Color(0.75, 1.0, 1.0, 0.85)

var _active: bool = false
var _target: Node2D
var _movement_component: MovementComponent

func _ready() -> void:
	visible = false
	z_index = 100
	set_process(false)
	_resolve_target()

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus == null:
		return
	bus.tower_placement_started.connect(_on_tower_placement_started)
	bus.tower_placement_finished.connect(_on_tower_placement_finished)
	bus.tower_placement_cancelled.connect(_on_tower_placement_finished)
	bus.night_started.connect(_on_night_started)

func _process(_delta: float) -> void:
	if _target == null:
		_resolve_target()
	if _target == null:
		return
	global_position = _target.global_position + _get_facing_direction() * placement_distance

func _draw() -> void:
	if not _active:
		return
	draw_circle(Vector2.ZERO, radius, fill_color)
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, outline_color, 1.5)
	draw_line(Vector2(-radius, 0.0), Vector2(radius, 0.0), outline_color, 1.0)
	draw_line(Vector2(0.0, -radius), Vector2(0.0, radius), outline_color, 1.0)

func _on_tower_placement_started(_tower_data: Resource) -> void:
	_active = true
	visible = true
	set_process(true)
	if _target != null:
		global_position = _target.global_position + _get_facing_direction() * placement_distance
	queue_redraw()

func _on_tower_placement_finished() -> void:
	_active = false
	visible = false
	set_process(false)
	queue_redraw()

func _on_night_started(_night_number: int, _plan: Resource) -> void:
	_on_tower_placement_finished()

func _resolve_target() -> void:
	_target = get_node_or_null(target_path) as Node2D
	if _target == null:
		_movement_component = null
		return
	_movement_component = _target.get_node_or_null("MovementComponent") as MovementComponent

func _get_facing_direction() -> Vector2:
	if _target != null and _target.has_method("get_facing_direction"):
		var facing: Variant = _target.call("get_facing_direction")
		if typeof(facing) == TYPE_VECTOR2 and Vector2(facing).length_squared() > 0.0001:
			return Vector2(facing).normalized()

	if _movement_component != null:
		var move_direction: Vector2 = _movement_component.get_last_move_direction()
		if move_direction.length_squared() > 0.0001:
			return move_direction.normalized()

	return Vector2.DOWN
