extends Node
class_name UpgradeService

signal upgrade_failed(reason: String)
signal tower_upgrade_available_changed(available: bool)

@export var slot_manager_path: NodePath = ^"../SlotManager"

@onready var slot_manager: SlotManager = get_node_or_null(slot_manager_path) as SlotManager

func _ready() -> void:
	_resolve_references()

func can_upgrade_tower_type(tower_id: StringName) -> bool:
	return _find_upgrade_slot(tower_id) != null

func get_upgrade_cost_for_tower_type(tower_id: StringName, fallback_cost: int = 0) -> int:
	var slot: BuildSlot = _find_upgrade_slot(tower_id)
	if slot == null:
		return fallback_cost
	return _get_slot_upgrade_cost(slot, fallback_cost)

func upgrade_tower_type(tower_id: StringName, fallback_cost: int = 0) -> bool:
	_resolve_references()

	var slot: BuildSlot = _find_upgrade_slot(tower_id)
	if slot == null:
		upgrade_failed.emit("Kein passender Turm mit Upgrade.")
		return false

	return upgrade_tower(slot, fallback_cost)

func upgrade_tower(slot: BuildSlot, fallback_cost: int = 0) -> bool:
	if slot == null or slot.current_tower == null:
		upgrade_failed.emit("Kein Turm ausgewaehlt.")
		return false

	if not _can_upgrade_slot(slot):
		upgrade_failed.emit("Turm ist bereits maximal ausgebaut.")
		return false

	var cost: int = _get_slot_upgrade_cost(slot, fallback_cost)
	var economy: Economy = get_node_or_null("/root/EconomySingleton") as Economy
	if economy == null:
		upgrade_failed.emit("Economy fehlt.")
		return false
	if not economy.spend(cost, "tower_upgrade"):
		upgrade_failed.emit("Nicht genug Gold.")
		return false

	slot.upgrade()
	return true

func _find_upgrade_slot(tower_id: StringName) -> BuildSlot:
	_resolve_references()
	if slot_manager == null:
		return null

	if _slot_matches(slot_manager.selected_slot, tower_id) and _can_upgrade_slot(slot_manager.selected_slot):
		return slot_manager.selected_slot

	for slot: BuildSlot in slot_manager.slots:
		if _slot_matches(slot, tower_id) and _can_upgrade_slot(slot):
			return slot

	return null

func _slot_matches(slot: BuildSlot, tower_id: StringName) -> bool:
	if slot == null or slot.current_tower == null:
		return false

	var tower: BaseTower = slot.current_tower as BaseTower
	if tower == null or tower.tower_data == null:
		return false
	return tower.tower_data.id == tower_id

func _can_upgrade_slot(slot: BuildSlot) -> bool:
	if slot == null or slot.current_tower == null:
		return false
	var tower: BaseTower = slot.current_tower as BaseTower
	if tower == null or tower.tower_data == null:
		return false
	return tower.level < tower.tower_data.levels.size()

func _get_slot_upgrade_cost(slot: BuildSlot, fallback_cost: int = 0) -> int:
	var tower: BaseTower = slot.current_tower as BaseTower
	if tower == null or tower.tower_data == null:
		return fallback_cost

	var level_data: TowerLevelData = _get_level_data(tower.tower_data, tower.level)
	if level_data == null or level_data.upgrade_cost <= 0:
		return fallback_cost
	return level_data.upgrade_cost

func _get_level_data(tower_data: TowerData, level: int) -> TowerLevelData:
	for candidate: TowerLevelData in tower_data.levels:
		if candidate != null and candidate.level == level:
			return candidate
	return null

func _resolve_references() -> void:
	slot_manager = get_node_or_null(slot_manager_path) as SlotManager
