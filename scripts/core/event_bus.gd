extends Node
class_name EventBusSingleton

# Combat
signal enemy_spawned(enemy: Node)
signal enemy_died(enemy: Node, killer: Node)
signal damage_dealt(target: Node, amount: float, source: Node)

# Economy
signal gold_earned(amount: int, source: Node)
signal gold_spent(amount: int, reason: String)
signal gold_changed(new_total: int)

# Flow
signal night_started(night_number: int, plan: Resource)
signal night_ended(night_number: int, outcome: StringName) # "victory" | "defeat"
signal day_started(night_number: int)
signal shop_opened()
signal shop_closed()

# Build
signal slot_selected(slot: Node)
signal tower_placed(slot: Node, tower: Node)
signal tower_sold(slot: Node, refund: int)
signal tower_upgraded(slot: Node, new_level: int)
signal tower_placement_started(tower_data: Resource)
signal tower_placement_finished()
signal tower_placement_cancelled()

# Hero
signal hero_leveled(new_level: int)
signal hero_weapon_changed(weapon: Resource)
signal hero_died()
signal house_destroyed()
