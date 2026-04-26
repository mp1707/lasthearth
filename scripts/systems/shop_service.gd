extends Node
class_name ShopService

signal offers_changed(offers: Array[TowerData])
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
@export var reroll_cost: int = 5
@export var slot_manager_path: NodePath = ^"../SlotManager"
@export var hero_path: NodePath = ^"../Hero"
@export var shop_screen_path: NodePath = ^"../FlowUI/ShopScreen"
@export var start_night_button_path: NodePath = ^"../FlowUI/StartNightButton"
@export var starting_gold: int = 50

var offers: Array[TowerData] = []
var pending_tower: TowerData
var day_mode: DayMode = DayMode.FREE

@onready var slot_manager: SlotManager = get_node_or_null(slot_manager_path) as SlotManager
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
		var tower_data: TowerData = _pick_tower(pool)
		if tower_data != null:
			offers.append(tower_data)

	offers_changed.emit(offers)

func purchase(offer_index: int) -> bool:
	if offer_index < 0 or offer_index >= offers.size():
		purchase_failed.emit("Ungueltiges Angebot.")
		return false

	var tower_data: TowerData = offers[offer_index]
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

func _pick_tower(pool: ShopPool) -> TowerData:
	var total_weight: float = 0.0
	for i: int in range(pool.entries.size()):
		if pool.entries[i] as TowerData == null:
			continue
		total_weight += _entry_weight(pool, i)

	if total_weight <= 0.0:
		return null

	var roll_value: float = randf() * total_weight
	var cursor: float = 0.0
	for i: int in range(pool.entries.size()):
		var tower_data: TowerData = pool.entries[i] as TowerData
		if tower_data == null:
			continue
		cursor += _entry_weight(pool, i)
		if roll_value <= cursor:
			return tower_data

	return null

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
		start_night_button.disabled = day_mode != DayMode.FREE

func _resolve_references() -> void:
	slot_manager = get_node_or_null(slot_manager_path) as SlotManager
	hero = get_node_or_null(hero_path) as Hero
	shop_screen = get_node_or_null(shop_screen_path) as CanvasItem
	start_night_button = get_node_or_null(start_night_button_path) as Button
