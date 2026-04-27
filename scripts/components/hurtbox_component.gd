extends Area2D
class_name HurtboxComponent

signal damage_received(amount: float, source: Node)

@export var health_component_path: NodePath
@export var invincible: bool = false
@export var damage_cooldown: float = 0.0
@export var receive_area_damage: bool = true
@export var receive_body_contact_damage: bool = false
@export var body_contact_padding: float = 0.0

@onready var _health_component: HealthComponent = _resolve_health_component()

var _cooldown_left: float = 0.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	_cooldown_left = maxf(0.0, _cooldown_left - delta)
	if _cooldown_left > 0.0:
		return

	if receive_area_damage:
		for area: Area2D in get_overlapping_areas():
			if _try_receive_area_damage(area):
				return

	if receive_body_contact_damage:
		for body: Node2D in get_overlapping_bodies():
			if _try_receive_body_contact_damage(body):
				return

func set_invincible(value: bool) -> void:
	invincible = value

func _on_area_entered(area: Area2D) -> void:
	if not receive_area_damage or invincible or _cooldown_left > 0.0:
		return

	_try_receive_area_damage(area)

func _on_body_entered(body: Node2D) -> void:
	if not receive_body_contact_damage or invincible or _cooldown_left > 0.0:
		return

	_try_receive_body_contact_damage(body)

func _try_receive_area_damage(area: Area2D) -> bool:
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
	if not hitbox.can_damage(owner_node):
		return false

	var amount: float = hitbox.get_damage()
	_cooldown_left = maxf(0.0, damage_cooldown)
	damage_received.emit(amount, source)
	print("Hurtbox received damage:", amount)

	if _health_component != null:
		_health_component.take_damage(amount, source)

	_try_apply_knockback(owner_node, source)

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.damage_dealt.emit(get_parent(), amount, source)

	hitbox.mark_damaged(owner_node)
	hitbox.damage_applied.emit(get_parent(), amount)
	return true

func _try_apply_knockback(owner_node: Node, source: Node) -> void:
	var owner_2d: Node2D = owner_node as Node2D
	var source_2d: Node2D = source as Node2D
	if owner_2d == null or source_2d == null:
		return

	var weapon: HeroWeapon = source as HeroWeapon
	if weapon == null or weapon.weapon_data == null:
		return

	var movement: EnemyMovementComponent = owner_node.get_node_or_null("EnemyMovementComponent") as EnemyMovementComponent
	if movement == null:
		return

	var direction: Vector2 = owner_2d.global_position - source_2d.global_position
	movement.apply_knockback(direction, weapon.weapon_data.knockback)

func _try_receive_body_contact_damage(body: Node2D) -> bool:
	if invincible or _cooldown_left > 0.0:
		return false
	if body == null or not body.has_method("get_contact_damage"):
		return false

	var owner_node: Node = get_parent()
	if body == owner_node:
		return false
	if owner_node != null and owner_node.is_ancestor_of(body):
		return false
	if not _is_body_contact_close_enough(owner_node as Node2D, body):
		return false

	var amount: float = float(body.call("get_contact_damage"))
	if amount <= 0.0:
		return false

	_cooldown_left = maxf(0.0, damage_cooldown)
	damage_received.emit(amount, body)
	print("Hurtbox received contact damage:", amount)

	if _health_component != null:
		_health_component.take_damage(amount, body)

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.damage_dealt.emit(get_parent(), amount, body)

	return true

func _is_body_contact_close_enough(owner_node: Node2D, body: Node2D) -> bool:
	if owner_node == null or body == null:
		return false

	var owner_radius: float = _collision_radius(owner_node)
	var body_radius: float = _collision_radius(body)
	var max_distance: float = maxf(1.0, owner_radius + body_radius + body_contact_padding)
	return owner_node.global_position.distance_to(body.global_position) <= max_distance

func _collision_radius(node: Node2D) -> float:
	var shape_node: CollisionShape2D = node.get_node_or_null("BodyCollisionShape2D") as CollisionShape2D
	if shape_node == null:
		shape_node = node.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if shape_node == null or shape_node.shape == null:
		return 10.0

	var circle: CircleShape2D = shape_node.shape as CircleShape2D
	if circle != null:
		return circle.radius * maxf(absf(shape_node.global_scale.x), absf(shape_node.global_scale.y))

	var rectangle: RectangleShape2D = shape_node.shape as RectangleShape2D
	if rectangle != null:
		return rectangle.size.length() * 0.5 * maxf(absf(shape_node.global_scale.x), absf(shape_node.global_scale.y))

	return 10.0

func _resolve_health_component() -> HealthComponent:
	if not health_component_path.is_empty():
		var node: Node = get_node_or_null(health_component_path)
		return node as HealthComponent

	var sibling: Node = get_parent().get_node_or_null("HealthComponent")
	return sibling as HealthComponent
