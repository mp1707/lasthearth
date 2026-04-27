extends Node
class_name SlowFieldComponent

@export var range_area_path: NodePath = ^"../RangeArea"
@export var candidate_group: StringName = &"enemy"
@export_range(0.05, 1.0, 0.05) var speed_multiplier: float = 1.0:
	set(value):
		speed_multiplier = clampf(value, 0.05, 1.0)
		_refresh_active_bodies()

var _active_bodies: Array[Node2D] = []

@onready var range_area: Area2D = get_node_or_null(range_area_path) as Area2D

func _ready() -> void:
	if range_area == null:
		push_warning("SlowFieldComponent: RangeArea nicht gefunden.")
		return

	range_area.body_entered.connect(_on_body_entered)
	range_area.body_exited.connect(_on_body_exited)

	for body: Node2D in range_area.get_overlapping_bodies():
		_on_body_entered(body)

func configure(level_data: TowerLevelData) -> void:
	if level_data == null:
		speed_multiplier = 1.0
		return
	speed_multiplier = level_data.speed_multiplier

func _exit_tree() -> void:
	for body: Node2D in _active_bodies.duplicate():
		_remove_modifier(body)
	_active_bodies.clear()

func _on_body_entered(body: Node2D) -> void:
	if body == null:
		return
	if not candidate_group.is_empty() and not body.is_in_group(candidate_group):
		return
	if _active_bodies.has(body):
		return

	_active_bodies.append(body)
	_apply_modifier(body)

func _on_body_exited(body: Node2D) -> void:
	_active_bodies.erase(body)
	_remove_modifier(body)

func _refresh_active_bodies() -> void:
	for body: Node2D in _active_bodies.duplicate():
		if not is_instance_valid(body):
			_active_bodies.erase(body)
			continue
		_apply_modifier(body)

func _apply_modifier(body: Node2D) -> void:
	if body == null or speed_multiplier >= 1.0:
		_remove_modifier(body)
		return

	var movement: EnemyMovementComponent = _movement_component(body)
	if movement != null:
		movement.set_speed_modifier(self, speed_multiplier)

func _remove_modifier(body: Node2D) -> void:
	if body == null or not is_instance_valid(body):
		return

	var movement: EnemyMovementComponent = _movement_component(body)
	if movement != null:
		movement.remove_speed_modifier(self)

func _movement_component(body: Node2D) -> EnemyMovementComponent:
	if body is Enemy:
		return (body as Enemy).movement_component
	return body.get_node_or_null("EnemyMovementComponent") as EnemyMovementComponent
