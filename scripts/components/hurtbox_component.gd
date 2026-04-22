extends Area2D
class_name HurtboxComponent

signal damage_applied(target: Node, amount: float)

@export var damage: float = 10.0

func get_damage() -> float:
	return damage
