extends Node
class_name Economy

signal gold_changed(new_total: int)

var gold: int = 0

func _ready() -> void:
	if has_node("/root/EventBus"):
		var bus: Node = get_node("/root/EventBus")
		if bus.has_signal("enemy_died"):
			bus.enemy_died.connect(_on_enemy_died)

func add(amount: int, source: Node = null) -> void:
	if amount <= 0:
		return
	gold += amount
	gold_changed.emit(gold)
	if has_node("/root/EventBus"):
		var bus: Node = get_node("/root/EventBus")
		bus.gold_earned.emit(amount, source)
		bus.gold_changed.emit(gold)

func can_afford(cost: int) -> bool:
	return gold >= cost

func spend(amount: int, reason: String) -> bool:
	if amount <= 0:
		return false
	if not can_afford(amount):
		return false
	gold -= amount
	gold_changed.emit(gold)
	if has_node("/root/EventBus"):
		var bus: Node = get_node("/root/EventBus")
		bus.gold_spent.emit(amount, reason)
		bus.gold_changed.emit(gold)
	return true

func reset() -> void:
	gold = 0
	gold_changed.emit(gold)
	if has_node("/root/EventBus"):
		var bus: Node = get_node("/root/EventBus")
		bus.gold_changed.emit(gold)

func _on_enemy_died(_enemy: Node, _killer: Node) -> void:
	# Gold-Drop-Werte kommen in Phase 7/13 aus EnemyData + LootComponent.
	pass
