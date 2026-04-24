extends Node
class_name EnemyMovementComponent

@export var speed: float = 50.0
@export var movement_strategy: MovementStrategy
@export var target_path: NodePath
@export var enabled: bool = true

var _target: Node2D
var _has_target_position: bool = false
var _target_position: Vector2 = Vector2.ZERO

func _ready() -> void:
	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node2D

func set_target(target: Node2D) -> void:
	_target = target
	_has_target_position = false

func get_target() -> Node2D:
	return _target

func set_target_position(target_position: Vector2) -> void:
	_target_position = target_position
	_has_target_position = true

func clear_target_position() -> void:
	_has_target_position = false

func set_enabled(value: bool) -> void:
	enabled = value

func apply_movement(body: CharacterBody2D) -> void:
	if body == null:
		return
	if not enabled or movement_strategy == null:
		body.velocity = Vector2.ZERO
		body.move_and_slide()
		return

	var next_velocity: Variant = Vector2.ZERO
	if _has_target_position and movement_strategy.has_method("get_velocity_to_position"):
		next_velocity = movement_strategy.call("get_velocity_to_position", body, _target_position, speed)
	elif _target != null and movement_strategy.has_method("get_velocity"):
		next_velocity = movement_strategy.call("get_velocity", body, _target, speed)

	body.velocity = next_velocity if typeof(next_velocity) == TYPE_VECTOR2 else Vector2.ZERO
	body.move_and_slide()
