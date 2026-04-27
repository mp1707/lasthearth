extends Area2D
class_name HitboxComponent

signal damage_applied(target: Node, amount: float)

@export var damage: float = 10.0
@export var hit_once_per_target: bool = false

var _damaged_targets: Array[Node] = []

func get_damage() -> float:
	return damage

func can_damage(target: Node) -> bool:
	if not hit_once_per_target:
		return true
	return target != null and not _damaged_targets.has(target)

func mark_damaged(target: Node) -> void:
	if not hit_once_per_target:
		return
	if target == null or _damaged_targets.has(target):
		return
	_damaged_targets.append(target)

func clear_damaged_targets() -> void:
	_damaged_targets.clear()
