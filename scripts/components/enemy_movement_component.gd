extends Node
class_name EnemyMovementComponent

@export var speed: float = 50.0
@export var movement_strategy: MovementStrategy
@export var target_path: NodePath
@export var enabled: bool = true

var _target: Node2D

func _ready() -> void:
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node2D

func set_target(target: Node2D) -> void:
	_target = target

func get_target() -> Node2D:
	return _target

func set_enabled(value: bool) -> void:
	enabled = value

func apply_movement(body: CharacterBody2D) -> void:
	if body == null:
		return
	if not enabled or _target == null or movement_strategy == null or not movement_strategy.has_method("get_velocity"):
		body.velocity = Vector2.ZERO
		body.move_and_slide()
		return

	var next_velocity: Variant = movement_strategy.call("get_velocity", body, _target, speed)
	body.velocity = next_velocity if typeof(next_velocity) == TYPE_VECTOR2 else Vector2.ZERO
	body.move_and_slide()
