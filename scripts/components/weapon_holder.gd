extends Node2D
class_name WeaponHolder

signal weapon_equipped(weapon_data: WeaponData)
signal attack_started(weapon_data: WeaponData, duration: float)
signal attack_finished(weapon_data: WeaponData)

var owner_hero: Hero
var current_weapon_data: WeaponData
var current_weapon: HeroWeapon
var _cooldown_left: float = 0.0
var _attack_active: bool = false
var _attack_time_left: float = 0.0

func _process(delta: float) -> void:
	_cooldown_left = maxf(0.0, _cooldown_left - delta)

	if not _attack_active:
		return

	_attack_time_left = maxf(0.0, _attack_time_left - delta)
	if _attack_time_left > 0.0:
		return

	_attack_active = false
	attack_finished.emit(current_weapon_data)

func setup(hero: Hero) -> void:
	owner_hero = hero

func equip(weapon_data: WeaponData) -> bool:
	if weapon_data == null:
		push_warning("WeaponHolder.equip: weapon_data ist null.")
		return false
	if weapon_data.weapon_scene == null:
		push_warning("WeaponHolder.equip: weapon_scene fehlt auf '%s'." % String(weapon_data.id))
		return false

	if current_weapon != null:
		current_weapon.queue_free()
		current_weapon = null

	var instance: Node = weapon_data.weapon_scene.instantiate()
	current_weapon = instance as HeroWeapon
	if current_weapon == null:
		push_warning("WeaponHolder.equip: weapon_scene muss HeroWeapon erben.")
		instance.queue_free()
		return false

	add_child(current_weapon)
	current_weapon_data = weapon_data
	current_weapon.setup(owner_hero, self, weapon_data)
	weapon_equipped.emit(weapon_data)
	_reset_timers()
	return true

func can_attack() -> bool:
	return current_weapon != null and current_weapon_data != null and _cooldown_left <= 0.0 and not _attack_active

func start_attack(direction: Vector2) -> float:
	if not can_attack():
		return 0.0

	var duration: float = current_weapon.perform_attack(direction)
	if duration <= 0.0:
		return 0.0

	var attacks_per_second: float = maxf(0.01, current_weapon_data.attack_rate)
	_cooldown_left = 1.0 / attacks_per_second
	_attack_active = true
	_attack_time_left = duration
	attack_started.emit(current_weapon_data, duration)
	return duration

func _reset_timers() -> void:
	_cooldown_left = 0.0
	_attack_active = false
	_attack_time_left = 0.0
