extends Resource
class_name NightModifierData

@export var id: StringName
@export var display_name: String = ""
@export var description: String = ""
@export var hp_multiplier: float = 1.0
@export var gold_multiplier: float = 1.0

func apply_to_enemy(data: EnemyData) -> EnemyData:
	if data == null:
		return null

	var modified: EnemyData = data.duplicate(false) as EnemyData
	if modified == null:
		return data

	modified.max_hp = data.max_hp * hp_multiplier
	modified.gold_drop = Vector2i(
		roundi(float(data.gold_drop.x) * gold_multiplier),
		roundi(float(data.gold_drop.y) * gold_multiplier)
	)
	return modified
