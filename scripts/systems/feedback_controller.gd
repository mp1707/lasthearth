extends CanvasLayer
class_name FeedbackController

@export var damage_number_duration: float = 0.4
@export var damage_number_rise: float = 18.0
@export var hit_freeze_duration: float = 0.05
@export var hit_freeze_scale: float = 0.08
@export var screenshake_duration: float = 0.12
@export var screenshake_strength: float = 4.0
@export var opening_fade_duration: float = 1.2
@export var feedback_font_size: int = 8

var _freeze_active: bool = false
var _shake_time_left: float = 0.0
var _shake_base_offset: Vector2 = Vector2.ZERO
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var _damage_numbers: Control = $DamageNumbers
@onready var _fade_overlay: ColorRect = $FadeOverlay
@onready var _quote_label: Label = $FadeOverlay/QuoteLabel

func _ready() -> void:
	_rng.randomize()
	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.damage_dealt.connect(_on_damage_dealt)
		bus.gold_earned.connect(_on_gold_earned)

	_play_opening_fade()

func _process(delta: float) -> void:
	_update_screenshake(delta)

func _on_damage_dealt(target: Node, amount: float, source: Node) -> void:
	var target_2d: Node2D = target as Node2D
	if target_2d != null:
		_spawn_damage_number(target_2d.global_position, amount)

	if target != null and target.is_in_group("enemy") and source is HeroWeapon:
		_start_hit_freeze()

	if target != null and target.is_in_group("house"):
		_start_screenshake()

func _on_gold_earned(amount: int, source: Node) -> void:
	var source_2d: Node2D = source as Node2D
	if source_2d != null:
		_spawn_floating_text(source_2d.global_position + Vector2(0.0, -10.0), "+%d" % amount, Color(1.0, 0.85, 0.2, 1.0))

func _spawn_damage_number(world_position: Vector2, amount: float) -> void:
	_spawn_floating_text(world_position + Vector2(0.0, -18.0), "%d" % roundi(amount), Color(1.0, 0.25, 0.18, 1.0))

func _spawn_floating_text(world_position: Vector2, text: String, color: Color) -> void:
	var camera: Camera2D = get_viewport().get_camera_2d()
	var screen_position: Vector2 = world_position
	if camera != null:
		var viewport_size: Vector2 = get_viewport().get_visible_rect().size
		screen_position = (world_position - camera.get_screen_center_position()) * camera.zoom + viewport_size * 0.5

	var label: Label = Label.new()
	label.text = text
	label.modulate = color
	label.position = screen_position
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", feedback_font_size)
	_damage_numbers.add_child(label)

	var tween: Tween = create_tween()
	tween.set_parallel(true)
	tween.tween_property(label, "position", screen_position + Vector2(0.0, -damage_number_rise), damage_number_duration)
	tween.tween_property(label, "modulate:a", 0.0, damage_number_duration)
	tween.chain().tween_callback(label.queue_free)

func _start_hit_freeze() -> void:
	if _freeze_active:
		return
	_freeze_active = true
	Engine.time_scale = hit_freeze_scale
	await get_tree().create_timer(hit_freeze_duration, true, false, true).timeout
	Engine.time_scale = 1.0
	_freeze_active = false

func _start_screenshake() -> void:
	_shake_time_left = screenshake_duration
	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera != null:
		_shake_base_offset = camera.offset

func _update_screenshake(delta: float) -> void:
	var camera: Camera2D = get_viewport().get_camera_2d()
	if camera == null:
		return
	if _shake_time_left <= 0.0:
		camera.offset = _shake_base_offset
		return

	_shake_time_left = maxf(0.0, _shake_time_left - delta)
	var intensity: float = _shake_time_left / maxf(0.01, screenshake_duration)
	camera.offset = _shake_base_offset + Vector2(
		_rng.randf_range(-screenshake_strength, screenshake_strength),
		_rng.randf_range(-screenshake_strength, screenshake_strength)
	) * intensity

func _play_opening_fade() -> void:
	_quote_label.text = "It's getting dark. They are coming. It's dangerous to go alone - take this."
	_quote_label.add_theme_font_size_override("font_size", feedback_font_size)
	_fade_overlay.visible = true
	_fade_overlay.modulate = Color.WHITE
	var tween: Tween = create_tween()
	tween.tween_interval(0.6)
	tween.tween_property(_fade_overlay, "modulate:a", 0.0, opening_fade_duration)
	tween.tween_callback(func() -> void: _fade_overlay.visible = false)
