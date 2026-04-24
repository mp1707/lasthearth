extends Node
class_name DataRegistry

var _by_id: Dictionary[StringName, Resource] = {}

func _ready() -> void:
	rebuild()

func rebuild() -> void:
	_by_id.clear()
	_scan_dir("res://data")

func get_by_id(id: StringName) -> Resource:
	return _by_id.get(id, null)

func get_weapon(id: StringName) -> Resource:
	return get_by_id(id)

func get_enemy(id: StringName) -> Resource:
	return get_by_id(id)

func get_tower(id: StringName) -> Resource:
	return get_by_id(id)

func get_faction(id: StringName) -> Resource:
	return get_by_id(id)

func has_id(id: StringName) -> bool:
	return _by_id.has(id)

func _scan_dir(path: String) -> void:
	var dir: DirAccess = DirAccess.open(path)
	if dir == null:
		return

	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while not entry.is_empty():
		if entry.begins_with("."):
			entry = dir.get_next()
			continue

		var child_path: String = path.path_join(entry)
		if dir.current_is_dir():
			_scan_dir(child_path)
		elif child_path.ends_with(".tres"):
			_register_resource(child_path)

		entry = dir.get_next()
	dir.list_dir_end()

func _register_resource(path: String) -> void:
	var res: Resource = load(path)
	if res == null:
		return

	var id_value: Variant = res.get("id")
	if id_value == null:
		return

	if typeof(id_value) != TYPE_STRING_NAME and typeof(id_value) != TYPE_STRING:
		return

	var id: StringName = StringName(id_value)
	if id == StringName():
		return

	_by_id[id] = res
