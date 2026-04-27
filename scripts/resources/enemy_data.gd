extends Resource
class_name EnemyData

enum EnemyVariant {
	NORMAL,
	ELITE,
	MINIBOSS,
}

@export var id: StringName
@export var faction: StringName
@export var variant: EnemyVariant = EnemyVariant.NORMAL
@export var enemy_scene: PackedScene
@export var max_hp: float = 1.0
@export var move_speed: float = 0.0
@export var contact_damage: float = 0.0
@export var gold_drop: Vector2i = Vector2i(0, 0)
@export var xp_drop: int = 0

@export_group("Presentation")
@export var sprite_texture: Texture2D
@export var sprite_scale: Vector2 = Vector2.ONE

@export_group("Behavior")
@export var targeting: TargetingStrategy
@export var movement: MovementStrategy
@export var abilities: Array[Resource] = []
