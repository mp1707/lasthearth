extends Area2D
class_name HurtboxComponent

signal damage_received(amount: float, source: Node)

@export var health_component_path: NodePath
@export var invincible: bool = false
@export var damage_cooldown: float = 0.0

@onready var _health_component: HealthComponent = _resolve_health_component()

var _cooldown_left: float = 0.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	_cooldown_left = maxf(0.0, _cooldown_left - delta)
	if _cooldown_left > 0.0:
		return

	for area: Area2D in get_overlapping_areas():
		if _try_receive_damage(area):
			return

func set_invincible(value: bool) -> void:
	invincible = value

func _on_area_entered(area: Area2D) -> void:
	if invincible or _cooldown_left > 0.0:
		return

	_try_receive_damage(area)

func _try_receive_damage(area: Area2D) -> bool:
	if invincible or _cooldown_left > 0.0:
		return false

	var hitbox: HitboxComponent = area as HitboxComponent
	if hitbox == null:
		return false

	var source: Node = hitbox.get_parent()
	var owner_node: Node = get_parent()
	if source == owner_node:
		return false
	if owner_node != null and owner_node.is_ancestor_of(source):
		return false

	var amount: float = hitbox.get_damage()
	_cooldown_left = maxf(0.0, damage_cooldown)
	damage_received.emit(amount, source)
	print("Hurtbox received damage:", amount)

	if _health_component != null:
		_health_component.take_damage(amount, source)

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.damage_dealt.emit(get_parent(), amount, source)

	hitbox.damage_applied.emit(get_parent(), amount)
	return true

func _resolve_health_component() -> HealthComponent:
	if not health_component_path.is_empty():
		var node: Node = get_node_or_null(health_component_path)
		return node as HealthComponent

	var sibling: Node = get_parent().get_node_or_null("HealthComponent")
	return sibling as HealthComponent
