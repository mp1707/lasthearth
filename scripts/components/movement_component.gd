extends Node
class_name MovementComponent

signal move_input_changed(input_vector: Vector2)
signal dash_started(duration: float)
signal dash_ended()
signal i_frames_started(duration: float)
signal i_frames_ended()

@export var speed: float = 140.0
@export var dash_speed_multiplier: float = 2.5
@export var dash_duration: float = 0.15
@export var dash_cooldown: float = 0.6
@export var input_enabled: bool = true

var _dash_time_left: float = 0.0
var _cooldown_time_left: float = 0.0
var _current_input_vector: Vector2 = Vector2.ZERO
var _last_non_zero_direction: Vector2 = Vector2.RIGHT
var _was_dashing: bool = false

@onready var _body: CharacterBody2D = get_parent() as CharacterBody2D

func _ready() -> void:
	if _body == null:
		push_warning("MovementComponent braucht CharacterBody2D als Parent.")

func _physics_process(delta: float) -> void:
	if _body == null:
		return

	_dash_time_left = maxf(0.0, _dash_time_left - delta)
	_cooldown_time_left = maxf(0.0, _cooldown_time_left - delta)
	var dashing_now: bool = _dash_time_left > 0.0

	var input_vector: Vector2 = _read_input_vector() if input_enabled else Vector2.ZERO
	_current_input_vector = input_vector
	move_input_changed.emit(input_vector)

	if input_vector != Vector2.ZERO:
		_last_non_zero_direction = input_vector

	var current_speed: float = speed
	if dashing_now:
		current_speed *= dash_speed_multiplier
	elif _was_dashing:
		dash_ended.emit()
		i_frames_ended.emit()

	var move_dir: Vector2 = input_vector
	if move_dir == Vector2.ZERO and dashing_now:
		move_dir = _last_non_zero_direction

	_body.velocity = move_dir * current_speed
	_body.move_and_slide()
	_was_dashing = dashing_now

func try_dash() -> bool:
	if not input_enabled:
		return false
	if _dash_time_left > 0.0:
		return false
	if _cooldown_time_left > 0.0:
		return false

	_dash_time_left = dash_duration
	_cooldown_time_left = dash_cooldown
	dash_started.emit(dash_duration)
	i_frames_started.emit(dash_duration)
	return true

func is_dashing() -> bool:
	return _dash_time_left > 0.0

func get_move_velocity() -> Vector2:
	if _body == null:
		return Vector2.ZERO
	return _body.velocity

func get_last_move_direction() -> Vector2:
	return _last_non_zero_direction

func get_input_direction() -> Vector2:
	if input_enabled:
		return _read_input_vector()
	return _current_input_vector

func set_input_enabled(value: bool) -> void:
	input_enabled = value
	if not input_enabled and _body != null:
		_body.velocity = Vector2.ZERO

func _read_input_vector() -> Vector2:
	var x: float = Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
	var y: float = Input.get_action_strength("move_down") - Input.get_action_strength("move_up")
	return Vector2(x, y).normalized()
