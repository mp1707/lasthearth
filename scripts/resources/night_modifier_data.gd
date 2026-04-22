extends Resource
class_name NightModifierData

@export var id: StringName
@export var display_name: String = ""
@export var description: String = ""
@export var hp_multiplier: float = 1.0
@export var gold_multiplier: float = 1.0

func apply_to_enemy(data: EnemyData) -> EnemyData:
	# Hook für Phase 17. Gibt aktuell unverändert zurück.
	return data
