extends Node
class_name EnemyMovementComponent

@export var speed: float = 50.0
@export var movement_strategy: MovementStrategy
@export var target_path: NodePath
@export var enabled: bool = true

var _target: Node2D
var _has_target_position: bool = false
var _target_position: Vector2 = Vector2.ZERO
var _speed_modifiers: Dictionary[int, float] = {}
var _knockback_velocity: Vector2 = Vector2.ZERO
var _knockback_time_left: float = 0.0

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

func set_speed_modifier(source: Object, multiplier: float) -> void:
	if source == null:
		return
	_speed_modifiers[source.get_instance_id()] = clampf(multiplier, 0.05, 1.0)

func remove_speed_modifier(source: Object) -> void:
	if source == null:
		return
	_speed_modifiers.erase(source.get_instance_id())

func clear_speed_modifiers() -> void:
	_speed_modifiers.clear()

func apply_movement(body: CharacterBody2D) -> void:
	if body == null:
		return

	if _knockback_time_left > 0.0:
		_knockback_time_left = maxf(0.0, _knockback_time_left - get_physics_process_delta_time())
		body.velocity = _knockback_velocity
		body.move_and_slide()
		return

	if not enabled or movement_strategy == null:
		body.velocity = Vector2.ZERO
		body.move_and_slide()
		return

	var next_velocity: Variant = Vector2.ZERO
	var effective_speed: float = speed * _combined_speed_multiplier()
	if _has_target_position and movement_strategy.has_method("get_velocity_to_position"):
		next_velocity = movement_strategy.call("get_velocity_to_position", body, _target_position, effective_speed)
	elif _target != null and movement_strategy.has_method("get_velocity"):
		next_velocity = movement_strategy.call("get_velocity", body, _target, effective_speed)

	body.velocity = next_velocity if typeof(next_velocity) == TYPE_VECTOR2 else Vector2.ZERO
	body.move_and_slide()

func apply_knockback(direction: Vector2, force: float, duration: float = 0.08) -> void:
	if force <= 0.0 or duration <= 0.0:
		return
	if direction == Vector2.ZERO:
		return

	_knockback_velocity = direction.normalized() * force
	_knockback_time_left = duration

func _combined_speed_multiplier() -> float:
	var combined: float = 1.0
	for multiplier: float in _speed_modifiers.values():
		combined *= multiplier
	return clampf(combined, 0.05, 1.0)
