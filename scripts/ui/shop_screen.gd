extends Control
class_name ShopScreen

@export var shop_service_path: NodePath

@onready var offer_buttons: Array[Button] = [%OfferButton1, %OfferButton2]
@onready var reroll_button: Button = %RerollButton
@onready var close_button: Button = %CloseButton
@onready var gold_label: Label = %GoldLabel
@onready var status_label: Label = %StatusLabel

var _shop_service: Node
var _selected_index: int = 0

func _ready() -> void:
	_shop_service = get_node_or_null(shop_service_path)
	for i: int in range(offer_buttons.size()):
		var button: Button = offer_buttons[i]
		button.pressed.connect(_on_offer_pressed.bind(i))
		button.focus_entered.connect(_on_button_focus_entered.bind(i))
		button.mouse_entered.connect(_on_button_mouse_entered.bind(i))
	reroll_button.pressed.connect(_on_reroll_pressed)
	reroll_button.focus_entered.connect(_on_button_focus_entered.bind(offer_buttons.size()))
	reroll_button.mouse_entered.connect(_on_button_mouse_entered.bind(offer_buttons.size()))
	close_button.pressed.connect(_on_close_pressed)
	close_button.focus_entered.connect(_on_button_focus_entered.bind(offer_buttons.size() + 1))
	close_button.mouse_entered.connect(_on_button_mouse_entered.bind(offer_buttons.size() + 1))
	visibility_changed.connect(_on_visibility_changed)

	_connect_service()
	_connect_economy()
	_refresh_gold()
	_focus_selected_button()

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return

	if event.is_action_pressed("move_down"):
		_select_next_button(1)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("move_up"):
		_select_next_button(-1)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("interact"):
		_activate_selected_button()
		get_viewport().set_input_as_handled()

func _connect_service() -> void:
	if _shop_service == null:
		status_label.text = "ShopService fehlt"
		_set_offer_buttons([])
		return

	_shop_service.connect("offers_changed", _on_offers_changed)
	_shop_service.connect("placement_started", _on_placement_started)
	_shop_service.connect("placement_finished", _on_placement_finished)
	_shop_service.connect("purchase_failed", _on_purchase_failed)
	_set_offer_buttons(_shop_service.get("offers"))

func _connect_economy() -> void:
	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.gold_changed.connect(_on_gold_changed)

func _on_offers_changed(offers: Array[Resource]) -> void:
	_set_offer_buttons(offers)
	if _shop_service != null and _shop_service.get("pending_tower") == null:
		status_label.text = "Waehle ein Angebot"

func _on_placement_started(tower_data: TowerData) -> void:
	status_label.text = "%s: Slot + E" % tower_data.display_name

func _on_placement_finished() -> void:
	status_label.text = "Waehle ein Angebot"

func _on_purchase_failed(reason: String) -> void:
	status_label.text = reason

func _on_offer_pressed(index: int) -> void:
	if _shop_service == null:
		return
	_selected_index = index
	_shop_service.call("purchase", index)

func _on_reroll_pressed() -> void:
	if _shop_service == null:
		return
	_selected_index = offer_buttons.size()
	_shop_service.call("reroll")

func _on_close_pressed() -> void:
	if _shop_service == null:
		return
	_selected_index = offer_buttons.size() + 1
	_shop_service.call("close_shop")

func _on_button_focus_entered(index: int) -> void:
	_selected_index = index

func _on_button_mouse_entered(index: int) -> void:
	_selected_index = index
	var buttons: Array[Button] = _buttons()
	if index >= 0 and index < buttons.size() and not buttons[index].disabled:
		buttons[index].grab_focus()

func _on_visibility_changed() -> void:
	if visible:
		_focus_selected_button()

func _on_gold_changed(new_total: int) -> void:
	gold_label.text = "Gold %d" % new_total

func _refresh_gold() -> void:
	var economy: Economy = get_node_or_null("/root/EconomySingleton") as Economy
	if economy == null:
		_on_gold_changed(0)
		return
	_on_gold_changed(economy.gold)

func _set_offer_buttons(offers: Array[Resource]) -> void:
	for i: int in range(offer_buttons.size()):
		var button: Button = offer_buttons[i]
		if i >= offers.size():
			button.text = "-"
			button.disabled = true
			continue

		var offer: Resource = offers[i]
		var display_name: String = String(_shop_service.call("get_offer_display_name", offer))
		var cost: int = int(_shop_service.call("get_offer_cost", offer))
		button.text = "%s  %dG" % [display_name, cost]
		button.disabled = false

	if _shop_service != null:
		reroll_button.text = "Reroll %dG" % int(_shop_service.get("reroll_cost"))

func _select_next_button(direction: int) -> void:
	var buttons: Array[Button] = _buttons()
	if buttons.is_empty():
		return

	var next_index: int = _selected_index
	for i: int in range(buttons.size()):
		next_index = wrapi(next_index + direction, 0, buttons.size())
		if not buttons[next_index].disabled:
			_selected_index = next_index
			_focus_selected_button()
			return

func _activate_selected_button() -> void:
	var buttons: Array[Button] = _buttons()
	_sync_selected_index_from_focus(buttons)
	if _selected_index < 0 or _selected_index >= buttons.size():
		return

	var button: Button = buttons[_selected_index]
	if button.disabled:
		return

	if _selected_index < offer_buttons.size():
		_on_offer_pressed(_selected_index)
	elif _selected_index == offer_buttons.size():
		_on_reroll_pressed()
	else:
		_on_close_pressed()

func _focus_selected_button() -> void:
	var buttons: Array[Button] = _buttons()
	if buttons.is_empty():
		return

	_selected_index = clampi(_selected_index, 0, buttons.size() - 1)
	if buttons[_selected_index].disabled:
		_select_next_button(1)
		return

	buttons[_selected_index].grab_focus()

func _sync_selected_index_from_focus(buttons: Array[Button]) -> void:
	var focused_button: Button = get_viewport().gui_get_focus_owner() as Button
	if focused_button == null:
		return

	var focused_index: int = buttons.find(focused_button)
	if focused_index >= 0:
		_selected_index = focused_index

func _buttons() -> Array[Button]:
	var buttons: Array[Button] = []
	buttons.append_array(offer_buttons)
	buttons.append(reroll_button)
	buttons.append(close_button)
	return buttons
