extends CharacterBody2D
class_name Enemy

signal configured(data: EnemyData)
signal released(enemy: Enemy)

@export var enemy_data: EnemyData
@export var target_path: NodePath
@export var fallback_target_group: StringName = &"hero"
@export var fallback_target_groups: Array[StringName] = [&"hero", &"house"]
@export var retarget_interval: float = 0.25
@export var hit_flash_duration: float = 0.08
@export var hit_flash_color: Color = Color(1.0, 1.0, 1.0, 1.0)

@onready var health_component: HealthComponent = get_node_or_null("HealthComponent") as HealthComponent
@onready var hitbox_component: HitboxComponent = get_node_or_null("HitboxComponent") as HitboxComponent
@onready var hurtbox_component: HurtboxComponent = get_node_or_null("HurtboxComponent") as HurtboxComponent
@onready var movement_component: EnemyMovementComponent = get_node_or_null("EnemyMovementComponent") as EnemyMovementComponent
@onready var loot_component: LootComponent = get_node_or_null("LootComponent") as LootComponent
@onready var state_machine: StateMachine = get_node_or_null("StateMachine") as StateMachine
@onready var sprite_2d: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D

var _is_dead: bool = false
var _last_damage_source: Node
var _retarget_time_left: float = 0.0
var _pool_managed: bool = false
var _default_collision_layer: int = 0
var _default_collision_mask: int = 0
var _default_sprite_texture: Texture2D
var _default_sprite_modulate: Color = Color.WHITE
var _hit_flash_tween: Tween

func _ready() -> void:
	_default_collision_layer = collision_layer
	_default_collision_mask = collision_mask
	if sprite_2d != null:
		_default_sprite_texture = sprite_2d.texture
		_default_sprite_modulate = sprite_2d.modulate
	add_to_group("enemy")

	if health_component != null:
		health_component.died.connect(_on_died)

	if hurtbox_component != null:
		hurtbox_component.damage_received.connect(_on_damage_received)

	var target: Node2D = _resolve_target()
	if movement_component != null:
		movement_component.set_target(target)

	if enemy_data != null:
		configure(enemy_data, target)

func configure(data: EnemyData, target: Node2D = null) -> void:
	enemy_data = data
	_is_dead = false
	_last_damage_source = null
	_retarget_time_left = 0.0
	visible = true
	process_mode = Node.PROCESS_MODE_INHERIT
	add_to_group("enemy")
	_set_collision_active(true)

	if health_component != null:
		health_component.max_hp = data.max_hp
		health_component.reset_health()

	if hitbox_component != null:
		hitbox_component.damage = data.contact_damage

	if movement_component != null:
		movement_component.speed = data.move_speed
		movement_component.movement_strategy = data.movement
		movement_component.clear_speed_modifiers()
		movement_component.set_enabled(true)
		if target != null:
			movement_component.set_target(target)
		else:
			_apply_target(_resolve_target())

	if loot_component != null:
		loot_component.configure(data.gold_drop, data.xp_drop)

	if sprite_2d != null:
		sprite_2d.texture = data.sprite_texture if data.sprite_texture != null else _default_sprite_texture
		sprite_2d.scale = data.sprite_scale
		sprite_2d.modulate = _default_sprite_modulate

	if state_machine != null and state_machine.has_state(&"SEEKING"):
		state_machine.transition_to(&"SEEKING")

	configured.emit(data)

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.enemy_spawned.emit(self)

func seek_target(delta: float) -> void:
	if _is_dead:
		return
	if movement_component == null:
		return

	_retarget_time_left = maxf(0.0, _retarget_time_left - delta)
	if _retarget_time_left <= 0.0:
		_apply_target(_resolve_target())
		_retarget_time_left = retarget_interval

	movement_component.apply_movement(self)

func stop_movement() -> void:
	velocity = Vector2.ZERO
	move_and_slide()
	if movement_component != null:
		movement_component.clear_speed_modifiers()
		movement_component.set_enabled(false)

func die(killer: Node = null) -> void:
	if _is_dead:
		return
	_is_dead = true
	stop_movement()

	var final_killer: Node = killer if killer != null else _last_damage_source
	if loot_component != null:
		loot_component.spawn_gold_pickup(global_position, get_parent(), self)

	var audio: AudioManager = get_node_or_null("/root/AudioManagerSingleton") as AudioManager
	if audio != null:
		audio.play_sfx(&"enemy_death")

	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.enemy_died.emit(self, final_killer)

	if _pool_managed:
		call_deferred("_emit_released")
		return

	queue_free()

func is_dead() -> bool:
	return _is_dead

func get_contact_damage() -> float:
	if _is_dead:
		return 0.0
	if enemy_data != null:
		return enemy_data.contact_damage
	if hitbox_component != null:
		return hitbox_component.damage
	return 0.0

func set_pool_managed(value: bool) -> void:
	_pool_managed = value

func reset_for_pool() -> void:
	_is_dead = true
	_last_damage_source = null
	_retarget_time_left = 0.0
	velocity = Vector2.ZERO
	visible = false
	process_mode = Node.PROCESS_MODE_DISABLED
	remove_from_group("enemy")
	_set_collision_active(false)
	if _hit_flash_tween != null:
		_hit_flash_tween.kill()
		_hit_flash_tween = null
	if sprite_2d != null:
		sprite_2d.modulate = _default_sprite_modulate
	if movement_component != null:
		movement_component.set_enabled(false)

func _emit_released() -> void:
	released.emit(self)

func _set_collision_active(active: bool) -> void:
	if active:
		collision_layer = _default_collision_layer
		collision_mask = _default_collision_mask
	else:
		collision_layer = 0
		collision_mask = 0

	for child: Node in get_children():
		var collision_object: CollisionObject2D = child as CollisionObject2D
		if collision_object != null:
			collision_object.set_deferred("monitoring", active)
			collision_object.set_deferred("monitorable", active)

		var collision_shape: CollisionShape2D = child as CollisionShape2D
		if collision_shape != null:
			collision_shape.set_deferred("disabled", not active)

func _on_damage_received(_amount: float, source: Node) -> void:
	_last_damage_source = source
	_play_hit_flash()

func _on_died(source: Node) -> void:
	_last_damage_source = source
	if state_machine != null and state_machine.has_state(&"DYING"):
		state_machine.transition_to(&"DYING", {"killer": source})
		return
	die(source)

func _resolve_target() -> Node2D:
	if not target_path.is_empty():
		var path_target: Node2D = get_node_or_null(target_path) as Node2D
		if path_target != null:
			return path_target

	var candidates: Array[Node2D] = []
	for group_name: StringName in _get_target_groups():
		var grouped_nodes: Array[Node] = get_tree().get_nodes_in_group(group_name)
		for node: Node in grouped_nodes:
			var node_2d: Node2D = node as Node2D
			if node_2d != null and not candidates.has(node_2d):
				candidates.append(node_2d)

	if enemy_data != null and enemy_data.targeting != null and enemy_data.targeting.has_method("pick_target"):
		var picked_target: Variant = enemy_data.targeting.call("pick_target", self, candidates)
		var picked_target_2d: Node2D = picked_target as Node2D
		if picked_target_2d != null:
			return picked_target_2d

	if not candidates.is_empty():
		return candidates[0]

	return null

func _get_target_groups() -> Array[StringName]:
	if not fallback_target_groups.is_empty():
		return fallback_target_groups
	if fallback_target_group != StringName():
		return [fallback_target_group]
	return []

func _apply_target(target: Node2D) -> void:
	if movement_component == null:
		return
	if target == null:
		movement_component.set_target(null)
		return

	movement_component.set_target(target)
	if target.has_method("get_target_position"):
		var target_position: Variant = target.call("get_target_position", self)
		if typeof(target_position) == TYPE_VECTOR2:
			movement_component.set_target_position(target_position)
			return
	movement_component.clear_target_position()

func _play_hit_flash() -> void:
	if sprite_2d == null or _is_dead:
		return

	if _hit_flash_tween != null:
		_hit_flash_tween.kill()

	sprite_2d.modulate = hit_flash_color
	_hit_flash_tween = create_tween()
	_hit_flash_tween.tween_property(sprite_2d, "modulate", _default_sprite_modulate, hit_flash_duration)
