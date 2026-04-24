extends Node2D
class_name BaseProjectile

signal released(projectile: BaseProjectile)

@export var default_behavior: Resource
@export var lifetime: float = 2.0
@export var hitbox_path: NodePath = ^"HitboxComponent"

var direction: Vector2 = Vector2.RIGHT
var speed: float = 220.0
var _behavior: Resource
var _lifetime_left: float = 0.0
var _pool_managed: bool = false
var _is_active: bool = false

@onready var hitbox_component: HitboxComponent = get_node_or_null(hitbox_path) as HitboxComponent

func _ready() -> void:
	if hitbox_component != null and not hitbox_component.damage_applied.is_connected(_on_damage_applied):
		hitbox_component.damage_applied.connect(_on_damage_applied)

func _process(delta: float) -> void:
	_lifetime_left -= delta
	if _lifetime_left <= 0.0:
		deactivate()
		return

	var active_behavior: Resource = _behavior if _behavior != null else default_behavior
	if active_behavior != null and active_behavior.has_method("step"):
		active_behavior.call("step", self, direction, speed, delta)
	else:
		global_position += direction * speed * delta

func configure(damage: float, travel_direction: Vector2, travel_speed: float, behavior: Resource = null) -> void:
	direction = travel_direction.normalized()
	if direction == Vector2.ZERO:
		direction = Vector2.RIGHT
	speed = travel_speed
	_behavior = behavior
	_lifetime_left = lifetime
	_is_active = true
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT

	if hitbox_component != null:
		hitbox_component.damage = damage
		hitbox_component.set_deferred("monitoring", true)
		hitbox_component.set_deferred("monitorable", true)

	rotation = direction.angle()

func set_pool_managed(value: bool) -> void:
	_pool_managed = value

func reset_for_pool() -> void:
	_is_active = false
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	if hitbox_component != null:
		hitbox_component.set_deferred("monitoring", false)
		hitbox_component.set_deferred("monitorable", false)

func deactivate() -> void:
	if not _is_active:
		return
	_is_active = false
	if hitbox_component != null:
		hitbox_component.set_deferred("monitoring", false)
		hitbox_component.set_deferred("monitorable", false)
	if _pool_managed:
		call_deferred("_emit_released")
		return
	queue_free()

func _on_damage_applied(_target: Node, _amount: float) -> void:
	deactivate()

func _emit_released() -> void:
	released.emit(self)
