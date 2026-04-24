extends Node2D
class_name EnemyDebugSpawner

@export var enemy_id: StringName = &"goblin_basic"
@export var spawn_action: StringName = &"debug_start_night"
@export var target_path: NodePath
@export var spawn_parent_path: NodePath

func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed(spawn_action):
		return
	spawn_at(get_global_mouse_position())

func spawn_at(spawn_position: Vector2) -> Enemy:
	var enemy_data: EnemyData = _get_enemy_data()
	if enemy_data == null:
		push_warning("EnemyDebugSpawner: EnemyData '%s' nicht gefunden." % String(enemy_id))
		return null

	if enemy_data.enemy_scene == null:
		push_warning("EnemyDebugSpawner: EnemyData '%s' hat keine enemy_scene." % String(enemy_id))
		return null

	var enemy: Enemy = enemy_data.enemy_scene.instantiate() as Enemy
	if enemy == null:
		push_warning("EnemyDebugSpawner: enemy_scene ist kein Enemy.")
		return null

	var parent_node: Node = _resolve_spawn_parent()
	parent_node.add_child(enemy)
	enemy.global_position = spawn_position
	enemy.configure(enemy_data, _resolve_target())
	return enemy

func _get_enemy_data() -> EnemyData:
	if not has_node("/root/DataRegistrySingleton"):
		return null

	var registry: DataRegistry = get_node("/root/DataRegistrySingleton")
	return registry.get_enemy(enemy_id) as EnemyData

func _resolve_target() -> Node2D:
	if target_path.is_empty():
		return null
	return get_node_or_null(target_path) as Node2D

func _resolve_spawn_parent() -> Node:
	if spawn_parent_path.is_empty():
		return get_parent()

	var parent_node: Node = get_node_or_null(spawn_parent_path)
	if parent_node == null:
		return get_parent()
	return parent_node
