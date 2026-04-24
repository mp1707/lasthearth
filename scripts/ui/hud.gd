extends CanvasLayer
class_name HUD

@export var hero_health_path: NodePath
@export var house_health_path: NodePath

@onready var hero_hp_bar: ProgressBar = %HeroHPBar
@onready var hero_hp_label: Label = %HeroHPLabel
@onready var house_hp_bar: ProgressBar = %HouseHPBar
@onready var house_hp_label: Label = %HouseHPLabel
@onready var gold_label: Label = %GoldLabel
@onready var night_label: Label = %NightLabel

var _hero_health: HealthComponent
var _house_health: HealthComponent

func _ready() -> void:
	_connect_health_components()
	_connect_global_signals()
	_refresh_gold()
	_refresh_night()

func _connect_health_components() -> void:
	_hero_health = get_node_or_null(hero_health_path) as HealthComponent
	_house_health = get_node_or_null(house_health_path) as HealthComponent

	if _hero_health != null:
		_hero_health.hp_changed.connect(_on_hero_hp_changed)
		_on_hero_hp_changed(_hero_health.hp, _hero_health.max_hp)
	else:
		_on_hero_hp_changed(0.0, 1.0)

	if _house_health != null:
		_house_health.hp_changed.connect(_on_house_hp_changed)
		_on_house_hp_changed(_house_health.hp, _house_health.max_hp)
	else:
		_on_house_hp_changed(0.0, 1.0)

func _connect_global_signals() -> void:
	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.gold_changed.connect(_on_gold_changed)
		bus.day_started.connect(_on_day_started)
		bus.night_started.connect(_on_night_started)

	var game_state: GameState = get_node_or_null("/root/GameStateSingleton") as GameState
	if game_state != null:
		game_state.night_changed.connect(_on_night_changed)

func _on_hero_hp_changed(current_hp: float, max_hp: float) -> void:
	_update_hp(hero_hp_bar, hero_hp_label, current_hp, max_hp)

func _on_house_hp_changed(current_hp: float, max_hp: float) -> void:
	_update_hp(house_hp_bar, house_hp_label, current_hp, max_hp)

func _on_gold_changed(new_total: int) -> void:
	gold_label.text = "Gold %d" % new_total

func _on_day_started(night_number: int) -> void:
	night_label.text = "Tag vor Nacht %d" % night_number

func _on_night_started(night_number: int, _plan: Resource) -> void:
	night_label.text = "Nacht %d" % night_number

func _on_night_changed(new_night: int) -> void:
	night_label.text = "Tag vor Nacht %d" % new_night

func _refresh_gold() -> void:
	var economy: Economy = get_node_or_null("/root/EconomySingleton") as Economy
	if economy == null:
		_on_gold_changed(0)
		return
	_on_gold_changed(economy.gold)

func _refresh_night() -> void:
	var game_state: GameState = get_node_or_null("/root/GameStateSingleton") as GameState
	if game_state == null:
		_on_day_started(1)
		return
	if game_state.phase == GameState.Phase.NIGHT:
		night_label.text = "Nacht %d" % game_state.current_night
	else:
		night_label.text = "Tag vor Nacht %d" % game_state.current_night

func _update_hp(bar: ProgressBar, label: Label, current_hp: float, max_hp: float) -> void:
	var safe_max: float = maxf(1.0, max_hp)
	bar.max_value = safe_max
	bar.value = clampf(current_hp, 0.0, safe_max)
	label.text = "%d/%d" % [roundi(current_hp), roundi(safe_max)]
