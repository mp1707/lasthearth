extends Area2D
class_name HitboxComponent

signal damage_received(amount: float, source: Node)

@export var health_component_path: NodePath
@export var invincible: bool = false

@onready var _health_component: HealthComponent = _resolve_health_component()

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func set_invincible(value: bool) -> void:
	invincible = value

func _on_area_entered(area: Area2D) -> void:
	if invincible:
		return

	var hurtbox: HurtboxComponent = area as HurtboxComponent
	if hurtbox == null:
		return

	var source: Node = hurtbox.get_parent()
	var owner_node: Node = get_parent()
	if source == owner_node:
		return
	# Ignore damage from own child hierarchy (z. B. Hero -> WeaponHolder -> Sword -> Hurtbox).
	if owner_node != null and owner_node.is_ancestor_of(source):
		return

	var amount: float = hurtbox.get_damage()
	damage_received.emit(amount, source)
	print("Hitbox received damage:", amount)

	if _health_component != null:
		_health_component.take_damage(amount, source)

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.damage_dealt.emit(get_parent(), amount, source)

	hurtbox.damage_applied.emit(get_parent(), amount)

func _resolve_health_component() -> HealthComponent:
	if not health_component_path.is_empty():
		var node: Node = get_node_or_null(health_component_path)
		return node as HealthComponent

	var sibling: Node = get_parent().get_node_or_null("HealthComponent")
	return sibling as HealthComponent
