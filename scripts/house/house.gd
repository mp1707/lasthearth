extends StaticBody2D
class_name House

signal destroyed()

@export var max_hp: float = 200.0
@export var hurt_tint_duration: float = 0.12

@onready var health_component: HealthComponent = get_node_or_null("HealthComponent") as HealthComponent
@onready var hurtbox_component: HurtboxComponent = get_node_or_null("HurtboxComponent") as HurtboxComponent

var _visual_items: Array[CanvasItem] = []
var _base_modulates: Dictionary[CanvasItem, Color] = {}
var _hurt_tint_left: float = 0.0
var _is_destroyed: bool = false

func _ready() -> void:
	add_to_group("house")

	_collect_visual_items()

	if health_component != null:
		health_component.max_hp = max_hp
		health_component.reset_health()
		health_component.hp_changed.connect(_on_hp_changed)
		health_component.died.connect(_on_died)

func _process(delta: float) -> void:
	if _visual_items.is_empty() or _hurt_tint_left <= 0.0:
		return

	_hurt_tint_left = maxf(0.0, _hurt_tint_left - delta)
	if _hurt_tint_left <= 0.0:
		_restore_visual_modulates()

func _on_hp_changed(current_hp: float, _max_hp: float) -> void:
	if current_hp <= 0.0:
		return
	_flash_damage()

func _on_died(_source: Node) -> void:
	if _is_destroyed:
		return
	_is_destroyed = true
	print("house_destroyed")
	destroyed.emit()

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.house_destroyed.emit()

func _flash_damage() -> void:
	if _visual_items.is_empty():
		return
	for item: CanvasItem in _visual_items:
		item.modulate = Color(1.0, 0.45, 0.35, 1.0)
	_hurt_tint_left = hurt_tint_duration

func get_target_position(origin: Node2D) -> Vector2:
	if origin == null:
		return global_position

	var collision_shape: CollisionShape2D = _resolve_hurtbox_collision_shape()
	if collision_shape == null:
		return global_position

	var rectangle: RectangleShape2D = collision_shape.shape as RectangleShape2D
	if rectangle == null:
		return collision_shape.global_position

	var local_origin: Vector2 = collision_shape.to_local(origin.global_position)
	var half_size: Vector2 = rectangle.size * 0.5
	var clamped: Vector2 = Vector2(
		clampf(local_origin.x, -half_size.x, half_size.x),
		clampf(local_origin.y, -half_size.y, half_size.y)
	)
	return collision_shape.to_global(clamped)

func _resolve_hurtbox_collision_shape() -> CollisionShape2D:
	if hurtbox_component == null:
		return null
	for child: Node in hurtbox_component.get_children():
		var collision_shape: CollisionShape2D = child as CollisionShape2D
		if collision_shape != null:
			return collision_shape
	return null

func _collect_visual_items() -> void:
	_visual_items.clear()
	_base_modulates.clear()

	_add_visual_item(get_node_or_null("Sprite2D") as CanvasItem)
	_add_visual_item(get_node_or_null("RoofOverlay") as CanvasItem)

func _add_visual_item(item: CanvasItem) -> void:
	if item == null or _visual_items.has(item):
		return
	_visual_items.append(item)
	_base_modulates[item] = item.modulate

func _restore_visual_modulates() -> void:
	for item: CanvasItem in _visual_items:
		var base_modulate: Color = _base_modulates.get(item, Color.WHITE)
		item.modulate = base_modulate
