extends Node
class_name Pool

var _inactive_by_scene: Dictionary[String, Array] = {}

func _ready() -> void:
	add_to_group("projectile_pool")

func acquire(scene: PackedScene) -> Node:
	if scene == null:
		return null

	var key: String = scene.resource_path
	var bucket: Array = _inactive_by_scene.get(key, [])
	var node: Node = null
	while not bucket.is_empty() and node == null:
		var candidate: Node = bucket.pop_back()
		if is_instance_valid(candidate):
			node = candidate
	_inactive_by_scene[key] = bucket

	if node == null:
		node = scene.instantiate()
		if node.has_method("set_pool_managed"):
			node.call("set_pool_managed", true)
		if node.has_signal("released"):
			node.connect("released", Callable(self, "release"))

	return node

func release(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return

	var pooled_scene_path: String = node.scene_file_path
	if pooled_scene_path.is_empty():
		node.queue_free()
		return

	if node.has_method("reset_for_pool"):
		node.call("reset_for_pool")

	if node.get_parent() != self:
		if node.get_parent() == null:
			add_child(node)
		else:
			node.reparent(self)

	var bucket: Array = _inactive_by_scene.get(pooled_scene_path, [])
	if not bucket.has(node):
		bucket.append(node)
	_inactive_by_scene[pooled_scene_path] = bucket
