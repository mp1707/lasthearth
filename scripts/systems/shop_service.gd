extends Node
class_name ShopService

signal offers_changed(offers: Array[Resource])
signal placement_started(tower_data: TowerData)
signal placement_finished()
signal purchase_failed(reason: String)

enum DayMode {
	FREE,
	SHOP,
	PLACING_TOWER,
}

@export var shop_pool_id: StringName = &"default_pool"
@export var offer_count: int = 2
@export var reroll_cost: int = 1
@export var slot_manager_path: NodePath = ^"../SlotManager"
@export var upgrade_service_path: NodePath = ^"../UpgradeService"
@export var hero_path: NodePath = ^"../Hero"
@export var shop_screen_path: NodePath = ^"../FlowUI/ShopScreen"
@export var start_night_button_path: NodePath = ^"../FlowUI/StartNightButton"
@export var starting_gold: int = 30
@export var night_plan_id_format: String = "night_%d"

var offers: Array[Resource] = []
var pending_tower: TowerData
var day_mode: DayMode = DayMode.FREE

@onready var slot_manager: SlotManager = get_node_or_null(slot_manager_path) as SlotManager
@onready var upgrade_service: Node = get_node_or_null(upgrade_service_path)
@onready var hero: Hero = get_node_or_null(hero_path) as Hero
@onready var shop_screen: CanvasItem = get_node_or_null(shop_screen_path) as CanvasItem
@onready var start_night_button: Button = get_node_or_null(start_night_button_path) as Button

func _ready() -> void:
	_seed_starting_gold()
	_resolve_references()

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.day_started.connect(_on_day_started)
		bus.night_started.connect(_on_night_started)
		bus.slot_selected.connect(_on_slot_selected)

	roll()

func roll() -> void:
	offers.clear()

	var pool: ShopPool = _get_shop_pool()
	if pool == null:
		push_warning("ShopService: ShopPool '%s' nicht gefunden." % String(shop_pool_id))
		offers_changed.emit(offers)
		return

	for i: int in range(maxi(0, offer_count)):
		var offer: Resource = _pick_offer(pool)
		if offer != null:
			offers.append(offer)

	offers_changed.emit(offers)

func purchase(offer_index: int) -> bool:
	if offer_index < 0 or offer_index >= offers.size():
		purchase_failed.emit("Ungueltiges Angebot.")
		return false

	var offer: Resource = offers[offer_index]
	if _is_upgrade_offer(offer):
		return _purchase_tower_upgrade(offer)

	var tower_data: TowerData = offer as TowerData
	if tower_data == null:
		purchase_failed.emit("Unbekanntes Angebot.")
		return false

	var economy: Economy = _economy()
	if economy == null:
		purchase_failed.emit("Economy fehlt.")
		return false
	if not economy.can_afford(tower_data.cost):
		purchase_failed.emit("Nicht genug Gold.")
		return false

	pending_tower = tower_data
	_set_day_mode(DayMode.PLACING_TOWER)
	placement_started.emit(tower_data)

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.shop_closed.emit()
		bus.tower_placement_started.emit(tower_data)

	return true

func reroll(cost: int = -1) -> bool:
	var actual_cost: int = reroll_cost if cost < 0 else cost
	var economy: Economy = _economy()
	if economy == null:
		purchase_failed.emit("Economy fehlt.")
		return false
	if not economy.spend(actual_cost, "shop_reroll"):
		purchase_failed.emit("Nicht genug Gold fuer Reroll.")
		return false

	pending_tower = null
	placement_finished.emit()
	roll()
	return true

func cancel_placement() -> void:
	if pending_tower == null:
		return
	pending_tower = null
	_set_day_mode(DayMode.FREE)
	placement_finished.emit()

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.tower_placement_cancelled.emit()

func close_shop() -> void:
	pending_tower = null
	_set_day_mode(DayMode.FREE)
	placement_finished.emit()

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.shop_closed.emit()

func _on_day_started(_night_number: int) -> void:
	_resolve_references()
	roll()
	_set_day_mode(DayMode.SHOP)

func _on_night_started(_night_number: int, _plan: Resource) -> void:
	cancel_placement()
	_set_day_mode(DayMode.FREE)

func _on_slot_selected(slot: Node) -> void:
	if pending_tower == null:
		return

	var build_slot: BuildSlot = slot as BuildSlot
	if build_slot == null:
		return
	if not build_slot.is_empty():
		purchase_failed.emit("Slot ist belegt.")
		return

	var economy: Economy = _economy()
	if economy == null:
		purchase_failed.emit("Economy fehlt.")
		return
	if not economy.spend(pending_tower.cost, "tower_purchase"):
		purchase_failed.emit("Nicht genug Gold.")
		return

	var placed_tower: Node2D = null
	if slot_manager != null:
		placed_tower = slot_manager.place(build_slot, pending_tower, 1)
	else:
		placed_tower = build_slot.place(pending_tower, 1)

	if placed_tower == null:
		economy.add(pending_tower.cost, self)
		purchase_failed.emit("Turm konnte nicht platziert werden.")
		return

	pending_tower = null
	_set_day_mode(DayMode.FREE)
	placement_finished.emit()

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.tower_placement_finished.emit()

func _get_shop_pool() -> ShopPool:
	var registry: DataRegistry = get_node_or_null("/root/DataRegistrySingleton") as DataRegistry
	if registry == null:
		return null
	return registry.get_by_id(shop_pool_id) as ShopPool

func _pick_offer(pool: ShopPool) -> Resource:
	var total_weight: float = 0.0
	for i: int in range(pool.entries.size()):
		var entry: Resource = pool.entries[i]
		if not _is_entry_available(entry):
			continue
		total_weight += _entry_weight(pool, i)

	if total_weight <= 0.0:
		return null

	var roll_value: float = randf() * total_weight
	var cursor: float = 0.0
	for i: int in range(pool.entries.size()):
		var entry: Resource = pool.entries[i]
		if not _is_entry_available(entry):
			continue
		cursor += _entry_weight(pool, i)
		if roll_value <= cursor:
			return entry

	return null

func _is_entry_available(entry: Resource) -> bool:
	if entry == null:
		return false
	if entry is TowerData:
		return true

	if not _is_upgrade_offer(entry):
		return false

	_resolve_references()
	if upgrade_service == null:
		return false
	return bool(upgrade_service.call("can_upgrade_tower_type", StringName(entry.get("target_tower_id"))))

func _purchase_tower_upgrade(upgrade_offer: Resource) -> bool:
	_resolve_references()
	if upgrade_service == null:
		purchase_failed.emit("UpgradeService fehlt.")
		return false

	var target_tower_id: StringName = StringName(upgrade_offer.get("target_tower_id"))
	var fallback_cost: int = int(upgrade_offer.get("fallback_cost"))
	var success: bool = bool(upgrade_service.call("upgrade_tower_type", target_tower_id, fallback_cost))
	if not success:
		purchase_failed.emit("Upgrade nicht moeglich.")
		return false

	roll()
	return true

func get_offer_display_name(offer: Resource) -> String:
	var tower_data: TowerData = offer as TowerData
	if tower_data != null:
		return tower_data.display_name

	if _is_upgrade_offer(offer):
		return String(offer.get("display_name"))

	return "-"

func get_offer_cost(offer: Resource) -> int:
	var tower_data: TowerData = offer as TowerData
	if tower_data != null:
		return tower_data.cost

	if _is_upgrade_offer(offer):
		_resolve_references()
		var target_tower_id: StringName = StringName(offer.get("target_tower_id"))
		var fallback_cost: int = int(offer.get("fallback_cost"))
		if upgrade_service != null:
			return int(upgrade_service.call("get_upgrade_cost_for_tower_type", target_tower_id, fallback_cost))
		return fallback_cost

	return 0

func _is_upgrade_offer(offer: Resource) -> bool:
	if offer == null:
		return false
	var target_tower_id: Variant = offer.get("target_tower_id")
	return target_tower_id != null and StringName(target_tower_id) != StringName()

func _entry_weight(pool: ShopPool, index: int) -> float:
	if index >= 0 and index < pool.weights.size():
		return maxf(0.0, pool.weights[index])
	return 1.0

func _seed_starting_gold() -> void:
	if starting_gold <= 0:
		return

	var game_state: GameState = get_node_or_null("/root/GameStateSingleton") as GameState
	var economy: Economy = _economy()
	if economy == null:
		return
	if game_state != null and game_state.current_night != 1:
		return
	if economy.gold <= 0:
		economy.add(starting_gold, self)

func _economy() -> Economy:
	return get_node_or_null("/root/EconomySingleton") as Economy

func _set_day_mode(new_mode: DayMode) -> void:
	day_mode = new_mode
	_resolve_references()

	if shop_screen != null:
		shop_screen.visible = day_mode == DayMode.SHOP

	if hero != null:
		hero.set_controls_enabled(day_mode != DayMode.SHOP)

	if start_night_button != null:
		start_night_button.disabled = day_mode != DayMode.FREE or not _has_current_night_plan()

func _resolve_references() -> void:
	slot_manager = get_node_or_null(slot_manager_path) as SlotManager
	upgrade_service = get_node_or_null(upgrade_service_path)
	hero = get_node_or_null(hero_path) as Hero
	shop_screen = get_node_or_null(shop_screen_path) as CanvasItem
	start_night_button = get_node_or_null(start_night_button_path) as Button

func _has_current_night_plan() -> bool:
	var registry: DataRegistry = get_node_or_null("/root/DataRegistrySingleton") as DataRegistry
	var game_state: GameState = get_node_or_null("/root/GameStateSingleton") as GameState
	if registry == null or game_state == null:
		return false

	var plan_id: StringName = StringName(night_plan_id_format % game_state.current_night)
	return registry.get_by_id(plan_id) is NightPlan
