extends Node
class_name LootComponent

@export var gold_drop: Vector2i = Vector2i.ZERO
@export var xp_drop: int = 0
@export var gold_pickup_scene: PackedScene = preload("res://scenes/pickups/GoldPickup.tscn")

func configure(gold_range: Vector2i, xp_amount: int) -> void:
	gold_drop = gold_range
	xp_drop = xp_amount

func roll_gold() -> int:
	var min_gold: int = mini(gold_drop.x, gold_drop.y)
	var max_gold: int = maxi(gold_drop.x, gold_drop.y)
	if max_gold <= 0:
		return 0
	return randi_range(maxi(0, min_gold), max_gold)

func spawn_gold_pickup(world_position: Vector2, parent: Node, source: Node = null) -> Area2D:
	var amount: int = roll_gold()
	if amount <= 0:
		return null
	if gold_pickup_scene == null:
		push_warning("LootComponent: gold_pickup_scene fehlt.")
		return null

	var pickup: Area2D = gold_pickup_scene.instantiate() as Area2D
	if pickup == null:
		push_warning("LootComponent: gold_pickup_scene ist kein Area2D.")
		return null

	var spawn_parent: Node = parent
	if spawn_parent == null:
		spawn_parent = get_tree().current_scene
	if spawn_parent == null:
		push_warning("LootComponent: Kein Parent fuer GoldPickup gefunden.")
		pickup.queue_free()
		return null

	pickup.set("value", amount)
	pickup.set_meta("loot_source", source)
	pickup.global_position = world_position
	spawn_parent.call_deferred("add_child", pickup)
	return pickup
