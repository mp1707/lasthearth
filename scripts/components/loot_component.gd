extends Node
class_name LootComponent

@export var gold_drop: Vector2i = Vector2i.ZERO
@export var xp_drop: int = 0

func configure(gold_range: Vector2i, xp_amount: int) -> void:
	gold_drop = gold_range
	xp_drop = xp_amount

func roll_gold() -> int:
	var min_gold: int = mini(gold_drop.x, gold_drop.y)
	var max_gold: int = maxi(gold_drop.x, gold_drop.y)
	if max_gold <= 0:
		return 0
	return randi_range(maxi(0, min_gold), max_gold)
