extends HeroWeapon
class_name SwordWeapon

@export var hitbox_path: NodePath = NodePath("HitboxComponent")
@export var animated_sprite_path: NodePath = NodePath("AnimatedSprite2D")
@export var attack_duration: float = 0.25
@export_range(0.0, 1.0, 0.01) var active_start_ratio: float = 0.2
@export_range(0.0, 1.0, 0.01) var active_end_ratio: float = 0.75
@export var overlay_offset: Vector2 = Vector2.ZERO
@export var swing_up_animation: StringName = &"swing_up"
@export var swing_down_animation: StringName = &"swing_down"
@export var swing_right_animation: StringName = &"swing_right"

var _hitbox: HitboxComponent
var _animated_sprite: AnimatedSprite2D
var _elapsed: float = 0.0
var _is_attacking: bool = false
var _facing: StringName = &"down"
var _warned_missing_animations: Dictionary = {}

func _ready() -> void:
	_hitbox = get_node_or_null(hitbox_path) as HitboxComponent
	_animated_sprite = get_node_or_null(animated_sprite_path) as AnimatedSprite2D
	_set_hitbox_enabled(false)
	_apply_overlay_pose()
	visible = false
	set_physics_process(false)

func setup(hero: Hero, holder: WeaponHolder, data: WeaponData) -> void:
	super.setup(hero, holder, data)
	if _hitbox != null and weapon_data != null:
		_hitbox.damage = weapon_data.base_damage
		_hitbox.hit_once_per_target = true

func perform_attack(direction: Vector2) -> float:
	var audio: AudioManager = get_node_or_null("/root/AudioManagerSingleton") as AudioManager
	if audio != null:
		audio.play_sfx(&"sword_swing")

	var normalized_direction: Vector2 = direction.normalized()
	if normalized_direction == Vector2.ZERO:
		normalized_direction = Vector2.DOWN

	_set_facing_from_vector(normalized_direction)
	_elapsed = 0.0
	_is_attacking = true
	_apply_overlay_pose()
	visible = true
	_play_attack_animation()
	set_physics_process(true)
	_set_hitbox_enabled(false)
	if _hitbox != null:
		_hitbox.clear_damaged_targets()
	return maxf(0.01, attack_duration)

func _physics_process(delta: float) -> void:
	if not _is_attacking:
		return

	_elapsed += delta
	var duration: float = maxf(0.01, attack_duration)
	var progress: float = clampf(_elapsed / duration, 0.0, 1.0)
	var in_active_window: bool = progress >= active_start_ratio and progress <= active_end_ratio
	_set_hitbox_enabled(in_active_window)

	if progress >= 1.0:
		_finish_attack()

func _finish_attack() -> void:
	_is_attacking = false
	set_physics_process(false)
	_set_hitbox_enabled(false)
	_stop_attack_animation()
	visible = false

func _set_hitbox_enabled(value: bool) -> void:
	if _hitbox == null:
		return
	_hitbox.monitoring = value
	_hitbox.monitorable = value

func _play_attack_animation() -> void:
	if _animated_sprite == null or _animated_sprite.sprite_frames == null:
		return

	var animation_name: StringName = _resolve_swing_animation()
	if animation_name == StringName():
		return

	var flip_h: bool = _facing == &"left"
	_animated_sprite.flip_h = flip_h
	_animated_sprite.play(animation_name)
	_animated_sprite.frame = 0
	_animated_sprite.frame_progress = 0.0

func _stop_attack_animation() -> void:
	if _animated_sprite == null:
		return
	_animated_sprite.stop()

func _set_facing_from_vector(direction: Vector2) -> void:
	var abs_x: float = absf(direction.x)
	var abs_y: float = absf(direction.y)
	if abs_y > abs_x:
		_facing = &"up" if direction.y < 0.0 else &"down"
	else:
		_facing = &"left" if direction.x < 0.0 else &"right"

func _resolve_swing_animation() -> StringName:
	if _animated_sprite == null or _animated_sprite.sprite_frames == null:
		return StringName()

	var animation_name: StringName = swing_down_animation
	match _facing:
		&"up":
			animation_name = swing_up_animation
		&"down":
			animation_name = swing_down_animation
		&"left":
			animation_name = swing_right_animation
		&"right":
			animation_name = swing_right_animation

	if _animated_sprite.sprite_frames.has_animation(animation_name):
		return animation_name

	if _animated_sprite.sprite_frames.has_animation(&"swing"):
		return &"swing"

	if not _warned_missing_animations.has(animation_name):
		push_warning("Sword: Animation '%s' fehlt auf AnimatedSprite2D." % String(animation_name))
		_warned_missing_animations[animation_name] = true
	return StringName()

func _apply_overlay_pose() -> void:
	position = overlay_offset
	rotation = 0.0
