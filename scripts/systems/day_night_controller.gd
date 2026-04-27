extends Node
class_name DayNightController

@export var state_machine_path: NodePath = ^"StateMachine"
@export var slot_manager_path: NodePath = ^"../SlotManager"
@export var start_night_button_path: NodePath
@export var shop_stub_path: NodePath
@export var night_plan_id_format: String = "night_%d"
@export var final_night: int = 2

@onready var state_machine: StateMachine = get_node_or_null(state_machine_path) as StateMachine
@onready var slot_manager: SlotManager = get_node_or_null(slot_manager_path) as SlotManager
@onready var start_night_button: Button = get_node_or_null(start_night_button_path) as Button
@onready var shop_stub: CanvasItem = get_node_or_null(shop_stub_path) as CanvasItem

func _ready() -> void:
	_resolve_references()
	if start_night_button != null and not start_night_button.pressed.is_connected(_on_start_night_pressed):
		start_night_button.pressed.connect(_on_start_night_pressed)

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.night_ended.connect(_on_night_ended)
		bus.hero_died.connect(_on_hero_died)
		bus.house_destroyed.connect(_on_house_destroyed)

func enter_day() -> void:
	_resolve_references()

	var game_state: GameState = _game_state()
	if game_state != null:
		game_state.phase = GameState.Phase.DAY

	if slot_manager != null:
		slot_manager.set_slot_highlights(true)

	if start_night_button != null:
		start_night_button.visible = true
		start_night_button.disabled = not _has_night_plan(_current_night())

	if shop_stub != null:
		shop_stub.visible = true

	var bus: EventBusSingleton = _event_bus()
	if bus != null:
		bus.day_started.emit(_current_night())
		bus.shop_opened.emit()

	print("day_started:", _current_night())

func enter_night() -> void:
	_resolve_references()

	var game_state: GameState = _game_state()
	if game_state != null:
		game_state.phase = GameState.Phase.NIGHT

	if slot_manager != null:
		slot_manager.set_slot_highlights(false)

	if start_night_button != null:
		start_night_button.visible = false
		start_night_button.disabled = true

	if shop_stub != null:
		shop_stub.visible = false

	var bus: EventBusSingleton = _event_bus()
	if bus != null:
		bus.shop_closed.emit()

	var night_number: int = _current_night()
	var plan: NightPlan = _get_night_plan(night_number)
	if plan == null:
		push_warning("DayNightController: NightPlan fuer Nacht %d nicht gefunden." % night_number)
		if state_machine != null:
			state_machine.transition_to(&"DAY")
		return

	if bus != null:
		bus.night_started.emit(night_number, plan)

func enter_game_over(reason: StringName) -> void:
	_resolve_references()

	var game_state: GameState = _game_state()
	if game_state != null:
		game_state.set_game_over(reason)

	if slot_manager != null:
		slot_manager.set_slot_highlights(false)

	if start_night_button != null:
		start_night_button.visible = false
		start_night_button.disabled = true

	if shop_stub != null:
		shop_stub.visible = false

	print("game_over:", reason)
	_route_to_end_screen(reason)

func _on_start_night_pressed() -> void:
	if state_machine == null:
		push_warning("DayNightController: StateMachine fehlt.")
		return
	if not _has_night_plan(_current_night()):
		push_warning("DayNightController: Keine NightPlan-Resource fuer Nacht %d." % _current_night())
		if start_night_button != null:
			start_night_button.disabled = true
		return
	state_machine.transition_to(&"NIGHT")

func _on_night_ended(_night_number: int, outcome: StringName) -> void:
	if state_machine == null:
		return

	if outcome != &"victory":
		var current_state: GameState = _game_state()
		if current_state != null and current_state.is_game_over:
			return
		state_machine.transition_to(&"GAME_OVER", {"reason": outcome})
		return

	var game_state: GameState = _game_state()
	if game_state != null:
		if _night_number >= final_night:
			state_machine.transition_to(&"GAME_OVER", {"reason": &"victory"})
			return
		game_state.set_night(game_state.current_night + 1)

	state_machine.transition_to(&"DAY")

func _on_hero_died() -> void:
	_transition_to_game_over(&"hero_died")

func _on_house_destroyed() -> void:
	_transition_to_game_over(&"house_destroyed")

func _transition_to_game_over(reason: StringName) -> void:
	if state_machine == null:
		return
	if not state_machine.transition_to(&"GAME_OVER", {"reason": reason}):
		enter_game_over(reason)

func _route_to_end_screen(reason: StringName) -> void:
	var router: SceneRouter = get_node_or_null("/root/SceneRouterSingleton") as SceneRouter
	if router == null:
		return

	var route: StringName = &"victory" if reason == &"victory" else &"game_over"
	router.call_deferred("goto", route)

func _get_night_plan(night_number: int) -> NightPlan:
	var registry: DataRegistry = get_node_or_null("/root/DataRegistrySingleton") as DataRegistry
	if registry == null:
		return null

	var plan_id: StringName = StringName(night_plan_id_format % night_number)
	return registry.get_by_id(plan_id) as NightPlan

func _has_night_plan(night_number: int) -> bool:
	return _get_night_plan(night_number) != null

func _current_night() -> int:
	var game_state: GameState = _game_state()
	if game_state == null:
		return 1
	return game_state.current_night

func _game_state() -> GameState:
	return get_node_or_null("/root/GameStateSingleton") as GameState

func _event_bus() -> EventBusSingleton:
	return get_node_or_null("/root/EventBus") as EventBusSingleton

func _resolve_references() -> void:
	state_machine = get_node_or_null(state_machine_path) as StateMachine
	slot_manager = get_node_or_null(slot_manager_path) as SlotManager
	start_night_button = get_node_or_null(start_night_button_path) as Button
	shop_stub = get_node_or_null(shop_stub_path) as CanvasItem
