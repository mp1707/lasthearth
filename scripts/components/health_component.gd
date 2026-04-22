extends Node
class_name HealthComponent

signal hp_changed(current_hp: float, max_hp: float)
signal died(source: Node)

@export var max_hp: float = 100.0
@export var start_full: bool = true
@export var hp: float = 100.0

func _ready() -> void:
	if start_full:
		hp = max_hp
	else:
		hp = clampf(hp, 0.0, max_hp)
	hp_changed.emit(hp, max_hp)

func take_damage(amount: float, source: Node = null) -> void:
	if amount <= 0.0 or hp <= 0.0:
		return
	hp = maxf(0.0, hp - amount)
	hp_changed.emit(hp, max_hp)
	if hp <= 0.0:
		died.emit(source)

func heal(amount: float) -> void:
	if amount <= 0.0 or hp <= 0.0:
		return
	hp = minf(max_hp, hp + amount)
	hp_changed.emit(hp, max_hp)

func reset_health() -> void:
	hp = max_hp
	hp_changed.emit(hp, max_hp)
