extends Resource
class_name TowerData

enum TowerCategory {
	DAMAGE,
	CC,
	UTILITY,
	TERRAFORM,
	RITUAL,
}

@export var id: StringName
@export var display_name: String = ""
@export var category: TowerCategory = TowerCategory.DAMAGE
@export var icon: Texture2D
@export var tower_scene: PackedScene
@export var cost: int = 0
@export var refund_ratio: float = 0.5
@export var levels: Array[TowerLevelData] = []
