extends Node
class_name DebugTowerPlacer

@export var tower_id: StringName = &"arrow_tower"
@export var place_on_slot_selected: bool = true

func _ready() -> void:
	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus == null:
		return
	if not bus.slot_selected.is_connected(_on_slot_selected):
		bus.slot_selected.connect(_on_slot_selected)

func _on_slot_selected(slot: Node) -> void:
	if not place_on_slot_selected:
		return

	var build_slot: BuildSlot = slot as BuildSlot
	if build_slot == null or not build_slot.is_empty():
		return

	var tower_data: TowerData = _get_tower_data()
	if tower_data == null:
		push_warning("DebugTowerPlacer: TowerData '%s' nicht gefunden." % String(tower_id))
		return

	build_slot.place(tower_data, 1)
	print("placed %s on %s" % [String(tower_id), build_slot.name])

func _get_tower_data() -> TowerData:
	var registry: DataRegistry = get_node_or_null("/root/DataRegistrySingleton") as DataRegistry
	if registry == null:
		return null
	return registry.get_tower(tower_id) as TowerData
