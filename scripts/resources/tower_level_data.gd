extends Resource
class_name TowerLevelData

@export var level: int = 1
@export var damage: float = 0.0
@export var attack_rate: float = 1.0
@export var tower_range: float = 0.0
@export var sprite_texture: Texture2D
@export var projectile_scene_override: PackedScene
@export var tower_scene_override: PackedScene
@export var upgrade_cost: int = 0
@export_group("Aura")
@export_range(0.05, 1.0, 0.05) var speed_multiplier: float = 1.0
