extends CharacterBody2D
class_name Hero

@onready var movement_component: MovementComponent = get_node("MovementComponent")
@onready var hurtbox_component: HurtboxComponent = get_node("HurtboxComponent")
@onready var health_component: HealthComponent = get_node("HealthComponent")
@onready var state_machine: StateMachine = get_node_or_null("StateMachine")
@onready var weapon_holder: WeaponHolder = get_node("VisualRoot/WeaponHolder")
@onready var camera_2d: Camera2D = get_node_or_null("Camera2D") as Camera2D
@onready var _animated_sprite: AnimatedSprite2D = _resolve_animated_sprite()

const START_WEAPON_ID: StringName = &"sword_basic"

@export var aim_with_mouse: bool = false
@export var hero_animated_sprite_path: NodePath = NodePath("VisualRoot/AnimatedSprite2D")
@export var mirror_walk_vertical_dirs_each_loop_horizontally: bool = true
@export_range(0.0, 1.0, 0.01) var night_zoom_out_ratio: float = 0.3
@export var night_zoom_transition_duration: float = 0.75

var _attack_locked: bool = false
var _facing: StringName = &"down"
var _current_visual_animation: StringName = StringName()
var _last_attack_direction: Vector2 = Vector2.DOWN
var _warned_missing_animations: Dictionary = {}
var _walk_cycle_flip_h: bool = false
var _last_walk_frame: int = -1
var _last_walk_animation: StringName = StringName()
var _day_camera_zoom: Vector2 = Vector2.ONE
var _camera_zoom_tween: Tween

func _ready() -> void:
	movement_component.i_frames_started.connect(_on_i_frames_started)
	movement_component.i_frames_ended.connect(_on_i_frames_ended)
	health_component.died.connect(_on_died)
	if camera_2d != null:
		camera_2d.make_current()
		_day_camera_zoom = camera_2d.zoom
		_connect_day_night_camera_zoom()
	weapon_holder.setup(self)
	_try_equip_start_weapon()
	play_idle_animation()

	if _animated_sprite == null:
		push_warning("Hero: AnimatedSprite2D nicht gefunden. Hero-Animationen sind deaktiviert.")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dash"):
		movement_component.try_dash()

func _process(_delta: float) -> void:
	_update_walk_loop_mirroring()

	if not _attack_locked:
		return
	if state_machine == null or state_machine.current_state == null:
		return
	if StringName(state_machine.current_state.name) == &"ATTACKING":
		return
	finish_attack()

func is_moving() -> bool:
	return movement_component.get_input_direction().length_squared() > 0.0001

func is_dashing() -> bool:
	return movement_component.is_dashing()

func set_controls_enabled(value: bool) -> void:
	movement_component.set_input_enabled(value)

func can_start_attack() -> bool:
	if _attack_locked:
		return false
	if health_component == null or health_component.hp <= 0.0:
		return false
	if is_dashing():
		return false
	if weapon_holder == null:
		return false
	return weapon_holder.can_attack()

func begin_attack() -> float:
	if not can_start_attack():
		return 0.0

	var direction: Vector2 = _get_attack_direction()
	_last_attack_direction = direction
	var duration: float = weapon_holder.start_attack(direction)
	if duration <= 0.0:
		return 0.0

	_attack_locked = true
	set_controls_enabled(false)
	play_attack_animation(direction)
	return duration

func finish_attack() -> void:
	if not _attack_locked:
		return
	_attack_locked = false
	if health_component != null and health_component.hp > 0.0:
		set_controls_enabled(true)

func _on_i_frames_started(_duration: float) -> void:
	hurtbox_component.set_invincible(true)

func _on_i_frames_ended() -> void:
	hurtbox_component.set_invincible(false)

func _on_died(_source: Node) -> void:
	_attack_locked = false
	set_controls_enabled(false)
	play_dead_animation()
	print("Hero died")
	if state_machine != null:
		state_machine.transition_to(&"DEAD")
	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.hero_died.emit()

func _connect_day_night_camera_zoom() -> void:
	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus == null:
		return
	if not bus.night_started.is_connected(_on_night_started):
		bus.night_started.connect(_on_night_started)
	if not bus.day_started.is_connected(_on_day_started):
		bus.day_started.connect(_on_day_started)

func _on_night_started(_night_number: int, _plan: Resource) -> void:
	var divisor: float = 1.0 + night_zoom_out_ratio
	_tween_camera_zoom(_day_camera_zoom / divisor)

func _on_day_started(_night_number: int) -> void:
	_tween_camera_zoom(_day_camera_zoom)

func _tween_camera_zoom(target_zoom: Vector2) -> void:
	if camera_2d == null:
		return

	if _camera_zoom_tween != null:
		_camera_zoom_tween.kill()

	_camera_zoom_tween = create_tween()
	_camera_zoom_tween.set_trans(Tween.TRANS_SINE)
	_camera_zoom_tween.set_ease(Tween.EASE_IN_OUT)
	_camera_zoom_tween.tween_property(camera_2d, "zoom", target_zoom, night_zoom_transition_duration)

func _get_attack_direction() -> Vector2:
	var move_direction: Vector2 = movement_component.get_last_move_direction()
	if not aim_with_mouse:
		return move_direction

	var to_mouse: Vector2 = get_global_mouse_position() - global_position
	if to_mouse.length_squared() > 1.0:
		return to_mouse.normalized()
	return move_direction

func _try_equip_start_weapon() -> void:
	if not has_node("/root/DataRegistrySingleton"):
		push_warning("Hero: DataRegistrySingleton fehlt, Startwaffe wird nicht ausgerüstet.")
		return

	var registry: DataRegistry = get_node("/root/DataRegistrySingleton")
	var weapon_resource: Resource = registry.get_weapon(START_WEAPON_ID)
	var weapon_data: WeaponData = weapon_resource as WeaponData
	if weapon_data == null:
		push_warning("Hero: Startwaffe '%s' nicht gefunden." % String(START_WEAPON_ID))
		return

	var equipped: bool = weapon_holder.equip(weapon_data)
	if not equipped:
		push_warning("Hero: Konnte Startwaffe '%s' nicht ausrüsten." % String(START_WEAPON_ID))
		return

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.hero_weapon_changed.emit(weapon_data)

func play_idle_animation() -> void:
	_play_facing_animation(&"idle", false)

func play_move_animation() -> void:
	_update_facing_from_input()
	_play_facing_animation(&"move", false)

func play_attack_animation(direction: Vector2) -> void:
	_set_facing_from_vector(direction)
	_play_facing_animation(&"attack", true)

func play_dead_animation() -> void:
	if _animated_sprite == null:
		modulate = Color(1.0, 0.25, 0.25, 1.0)
		return

	var animation_name: StringName = &"dead"
	if _animated_sprite.sprite_frames != null and _animated_sprite.sprite_frames.has_animation(animation_name):
		_animated_sprite.flip_h = false
		_animated_sprite.flip_v = false
		_animated_sprite.play(animation_name)
		_current_visual_animation = animation_name
		return

	_animated_sprite.stop()
	_animated_sprite.modulate = Color(1.0, 0.25, 0.25, 1.0)

func get_last_attack_direction() -> Vector2:
	return _last_attack_direction

func get_facing_direction() -> Vector2:
	match _facing:
		&"up":
			return Vector2.UP
		&"down":
			return Vector2.DOWN
		&"left":
			return Vector2.LEFT
		_:
			return Vector2.RIGHT

func _update_facing_from_input() -> void:
	var input_direction: Vector2 = movement_component.get_input_direction()
	if input_direction.length_squared() <= 0.0001:
		return
	_set_facing_from_vector(input_direction)

func _set_facing_from_vector(direction: Vector2) -> void:
	if direction == Vector2.ZERO:
		return

	var abs_x: float = absf(direction.x)
	var abs_y: float = absf(direction.y)
	if abs_y > abs_x:
		_facing = &"up" if direction.y < 0.0 else &"down"
	else:
		_facing = &"left" if direction.x < 0.0 else &"right"

func _play_facing_animation(base_name: StringName, restart: bool) -> void:
	if _animated_sprite == null or _animated_sprite.sprite_frames == null:
		return

	var animation_name: StringName = StringName()
	var flip_h: bool = false
	match _facing:
		&"up":
			animation_name = _make_animation_name(base_name, &"up")
		&"down":
			animation_name = _make_animation_name(base_name, &"down")
		&"left":
			animation_name = _make_animation_name(base_name, &"right")
			flip_h = true
		_:
			animation_name = _make_animation_name(base_name, &"right")

	if base_name == &"move" and (_facing == &"up" or _facing == &"down") and mirror_walk_vertical_dirs_each_loop_horizontally:
		flip_h = _walk_cycle_flip_h

	if not _animated_sprite.sprite_frames.has_animation(animation_name):
		var fallback_direction: StringName = _facing
		if fallback_direction == &"left":
			fallback_direction = &"right"
		var fallback_name: StringName = _make_animation_name(base_name, fallback_direction)
		if not _animated_sprite.sprite_frames.has_animation(fallback_name):
			if not _warned_missing_animations.has(animation_name):
				push_warning("Hero: Animation '%s' fehlt auf AnimatedSprite2D." % String(animation_name))
				_warned_missing_animations[animation_name] = true
			return
		animation_name = fallback_name

	if not restart and _current_visual_animation == animation_name and _animated_sprite.flip_h == flip_h and _animated_sprite.is_playing():
		return

	_animated_sprite.flip_h = flip_h
	_animated_sprite.flip_v = false
	_animated_sprite.play(animation_name)
	_current_visual_animation = animation_name

	if restart:
		_animated_sprite.frame = 0
		_animated_sprite.frame_progress = 0.0

func _make_animation_name(base_name: StringName, direction: StringName) -> StringName:
	return StringName("%s_%s" % [String(base_name), String(direction)])

func _resolve_animated_sprite() -> AnimatedSprite2D:
	var from_path: AnimatedSprite2D = get_node_or_null(hero_animated_sprite_path) as AnimatedSprite2D
	if from_path != null:
		return from_path

	var visual_root: Node = get_node_or_null("VisualRoot")
	if visual_root == null:
		return null

	for child: Node in visual_root.get_children():
		var sprite: AnimatedSprite2D = child as AnimatedSprite2D
		if sprite != null:
			return sprite

	return null

func _update_walk_loop_mirroring() -> void:
	if _animated_sprite == null or _animated_sprite.sprite_frames == null:
		return
	if not mirror_walk_vertical_dirs_each_loop_horizontally:
		_walk_cycle_flip_h = false
		_last_walk_animation = StringName()
		_last_walk_frame = -1
		return

	var animation_name: StringName = _animated_sprite.animation
	if animation_name != &"move_up" and animation_name != &"move_down":
		_last_walk_animation = StringName()
		_last_walk_frame = -1
		return
	if not _animated_sprite.is_playing():
		return

	var frame_count: int = _animated_sprite.sprite_frames.get_frame_count(animation_name)
	if frame_count <= 1:
		return

	var current_frame: int = _animated_sprite.frame
	if _last_walk_animation != animation_name:
		_last_walk_animation = animation_name
		_last_walk_frame = current_frame
		return

	if _last_walk_frame == frame_count - 1 and current_frame == 0:
		_walk_cycle_flip_h = not _walk_cycle_flip_h
		_animated_sprite.flip_h = _walk_cycle_flip_h

	_last_walk_frame = current_frame
