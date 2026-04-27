extends Node
class_name WaveDirector

signal wave_started(wave: WavePattern)
signal wave_finished(wave: WavePattern)

@export var spawn_parent_path: NodePath = ^".."
@export var spawn_zones_parent_path: NodePath = ^"../SpawnZones"
@export var enemy_pool_path: NodePath = ^"../EnemyPool"
@export var debug_start_enabled: bool = false
@export var debug_start_action: StringName = &"debug_start_night"
@export var debug_night_plan_id: StringName = &"night_1"

var _active_plan: NightPlan
var _active_night_number: int = 0
var _elapsed: float = 0.0
var _alive_enemies: int = 0
var _spawn_states: Array[Dictionary] = []
var _spawn_zones: Dictionary[StringName, Marker2D] = {}

func _ready() -> void:
	_cache_spawn_zones()

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.night_started.connect(_on_night_started)
		bus.enemy_died.connect(_on_enemy_died)
		bus.hero_died.connect(_on_defeat)
		bus.house_destroyed.connect(_on_defeat)

func _unhandled_input(event: InputEvent) -> void:
	if not debug_start_enabled:
		return
	if debug_start_action == StringName():
		return
	if not event.is_action_pressed(debug_start_action):
		return
	if _active_plan != null:
		return

	var registry: DataRegistry = get_node_or_null("/root/DataRegistrySingleton") as DataRegistry
	if registry == null:
		push_warning("WaveDirector: DataRegistrySingleton nicht gefunden.")
		return

	var plan: NightPlan = registry.get_by_id(debug_night_plan_id) as NightPlan
	if plan == null:
		push_warning("WaveDirector: NightPlan '%s' nicht gefunden." % String(debug_night_plan_id))
		return

	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.night_started.emit(plan.night_number, plan)

func _process(delta: float) -> void:
	if _active_plan == null:
		return

	_elapsed += delta
	for state: Dictionary in _spawn_states:
		_process_wave_state(state)

	if _all_waves_finished() and _alive_enemies <= 0:
		_finish_night(&"victory")

func _on_night_started(night_number: int, plan_resource: Resource) -> void:
	var plan: NightPlan = plan_resource as NightPlan
	if plan == null:
		push_warning("WaveDirector: night_started ohne NightPlan empfangen.")
		return

	_cache_spawn_zones()
	_active_plan = plan
	_active_night_number = night_number
	_elapsed = 0.0
	_alive_enemies = 0
	_spawn_states.clear()

	for scheduled_wave: ScheduledWave in plan.waves:
		if scheduled_wave == null or scheduled_wave.wave == null:
			continue
		_spawn_states.append({
			"scheduled": scheduled_wave,
			"spawned": 0,
			"next_spawn_time": scheduled_wave.start_time,
			"started": false,
			"finished": false,
		})

	print("night_started:", night_number)

func _on_enemy_died(_enemy: Node, _killer: Node) -> void:
	if _active_plan == null:
		return
	_alive_enemies = maxi(0, _alive_enemies - 1)

func _on_defeat() -> void:
	if _active_plan == null:
		return
	_finish_night(&"defeat")

func _process_wave_state(state: Dictionary) -> void:
	if bool(state.get("finished", false)):
		return

	var scheduled_wave: ScheduledWave = state.get("scheduled") as ScheduledWave
	if scheduled_wave == null or scheduled_wave.wave == null:
		state["finished"] = true
		return

	var wave: WavePattern = scheduled_wave.wave
	if _elapsed < scheduled_wave.start_time:
		return

	if not bool(state.get("started", false)):
		state["started"] = true
		wave_started.emit(wave)

	var spawned: int = int(state.get("spawned", 0))
	if spawned >= wave.count:
		state["finished"] = true
		wave_finished.emit(wave)
		return

	var next_spawn_time: float = float(state.get("next_spawn_time", scheduled_wave.start_time))
	while spawned < wave.count and _elapsed >= next_spawn_time:
		if _spawn_enemy(wave):
			spawned += 1
			_alive_enemies += 1
		else:
			break
		next_spawn_time += maxf(0.01, wave.interval_seconds)

	state["spawned"] = spawned
	state["next_spawn_time"] = next_spawn_time

func _spawn_enemy(wave: WavePattern) -> bool:
	var enemy_data: EnemyData = _enemy_data_for_wave(wave)
	if enemy_data == null:
		push_warning("WaveDirector: Wave '%s' hat keine EnemyData." % String(wave.id))
		return false
	if enemy_data.enemy_scene == null:
		push_warning("WaveDirector: EnemyData '%s' hat keine enemy_scene." % String(enemy_data.id))
		return false

	var marker: Marker2D = _spawn_zones.get(wave.spawn_zone_id, null)
	if marker == null:
		push_warning("WaveDirector: Spawn-Zone '%s' nicht gefunden." % String(wave.spawn_zone_id))
		return false

	var enemy: Enemy = null
	var pool: Pool = get_node_or_null(enemy_pool_path) as Pool
	if pool != null:
		enemy = pool.acquire(enemy_data.enemy_scene) as Enemy
	else:
		enemy = enemy_data.enemy_scene.instantiate() as Enemy

	if enemy == null:
		push_warning("WaveDirector: enemy_scene ist kein Enemy.")
		return false

	var spawn_parent: Node = _resolve_spawn_parent()
	if enemy.get_parent() != spawn_parent:
		if enemy.get_parent() == null:
			spawn_parent.add_child(enemy)
		else:
			enemy.reparent(spawn_parent)

	enemy.global_position = marker.global_position
	enemy.configure(enemy_data)
	return true

func _enemy_data_for_wave(wave: WavePattern) -> EnemyData:
	if wave == null:
		return null
	if _active_plan == null or _active_plan.modifier == null:
		return wave.enemy
	return _active_plan.modifier.apply_to_enemy(wave.enemy)

func _finish_night(outcome: StringName) -> void:
	var night_number: int = _active_night_number
	_active_plan = null
	_spawn_states.clear()

	print("night_ended %s" % String(outcome))
	var bus: EventBusSingleton = get_node_or_null("/root/EventBus") as EventBusSingleton
	if bus != null:
		bus.night_ended.emit(night_number, outcome)

func _all_waves_finished() -> bool:
	if _spawn_states.is_empty():
		return true

	for state: Dictionary in _spawn_states:
		if not bool(state.get("finished", false)):
			return false
	return true

func _cache_spawn_zones() -> void:
	_spawn_zones.clear()

	var parent: Node = get_node_or_null(spawn_zones_parent_path)
	if parent == null:
		return

	for child: Node in parent.get_children():
		var marker: Marker2D = child as Marker2D
		if marker == null:
			continue
		_spawn_zones[StringName(marker.name)] = marker

func _resolve_spawn_parent() -> Node:
	if spawn_parent_path.is_empty():
		return get_parent()

	var parent_node: Node = get_node_or_null(spawn_parent_path)
	if parent_node == null:
		return get_parent()
	return parent_node
