extends Node
class_name TowerWeaponComponent

@export var projectile_scene: PackedScene
@export var projectile_behavior: Resource
@export var damage: float = 10.0
@export var attacks_per_second: float = 1.0
@export var projectile_speed: float = 220.0
@export var spawn_offset: Vector2 = Vector2(0.0, -12.0)
@export var targeting_component_path: NodePath = ^"../TargetingComponent"

var _cooldown_left: float = 0.0

@onready var targeting_component: TowerTargetingComponent = get_node_or_null(targeting_component_path) as TowerTargetingComponent
@onready var tower: Node2D = get_parent() as Node2D

func _process(delta: float) -> void:
	_cooldown_left = maxf(0.0, _cooldown_left - delta)
	if _cooldown_left > 0.0:
		return
	if tower == null or targeting_component == null:
		return

	var target: Node2D = targeting_component.pick_target(tower)
	if target == null:
		return

	_fire_at(target)
	_cooldown_left = 1.0 / maxf(0.01, attacks_per_second)

func configure(level_data: TowerLevelData, behavior: Resource) -> void:
	if level_data == null:
		return

	damage = level_data.damage
	attacks_per_second = level_data.attack_rate
	if level_data.projectile_scene_override != null:
		projectile_scene = level_data.projectile_scene_override
	if behavior != null:
		projectile_behavior = behavior

func _fire_at(target: Node2D) -> void:
	if projectile_scene == null:
		return

	var spawn_position: Vector2 = tower.global_position + spawn_offset
	var direction: Vector2 = target.global_position - spawn_position
	if direction.length_squared() <= 0.0001:
		direction = Vector2.UP

	var projectile: BaseProjectile = _acquire_projectile()
	if projectile == null:
		return

	var projectile_parent: Node = _resolve_projectile_parent()
	if projectile.get_parent() != projectile_parent:
		if projectile.get_parent() == null:
			projectile_parent.add_child(projectile)
		else:
			projectile.reparent(projectile_parent)

	projectile.global_position = spawn_position
	projectile.configure(damage, direction.normalized(), projectile_speed, projectile_behavior)

func _acquire_projectile() -> BaseProjectile:
	var pool: Pool = _find_projectile_pool()
	if pool != null:
		var pooled: Node = pool.acquire(projectile_scene)
		return pooled as BaseProjectile

	var projectile: BaseProjectile = projectile_scene.instantiate() as BaseProjectile
	if projectile == null:
		push_warning("TowerWeaponComponent: projectile_scene ist kein BaseProjectile.")
	return projectile

func _resolve_projectile_parent() -> Node:
	var current_scene: Node = get_tree().current_scene
	if current_scene != null:
		return current_scene
	return tower.get_parent()

func _find_projectile_pool() -> Pool:
	var pools: Array[Node] = get_tree().get_nodes_in_group(&"projectile_pool")
	if pools.is_empty():
		return null
	return pools[0] as Pool
