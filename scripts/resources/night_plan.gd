extends Resource
class_name NightPlan

@export var id: StringName
@export var night_number: int = 1
@export var primary_faction: FactionData
@export var modifier: NightModifierData
@export var waves: Array[ScheduledWave] = []
@export var boss: EnemyData
