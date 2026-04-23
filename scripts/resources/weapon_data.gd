extends Resource
class_name WeaponData

@export var id: StringName
@export var display_name: String = ""
@export var icon: Texture2D
@export var weapon_scene: PackedScene
@export var base_damage: float = 0.0
@export var attack_rate: float = 1.0
@export var weapon_range: float = 0.0
@export var knockback: float = 0.0

@export_group("Upgrade")
@export var upgrade_levels: Array[WeaponUpgradeLevel] = []
