extends Node2D
class_name BaseTower

@export var tower_data: TowerData
@export var level: int = 1
@export var projectile_behavior: Resource
@export var debug_draw_range: bool = true

@onready var range_area: Area2D = get_node_or_null("RangeArea") as Area2D
@onready var range_shape: CollisionShape2D = get_node_or_null("RangeArea/CollisionShape2D") as CollisionShape2D
@onready var sprite: Sprite2D = get_node_or_null("Sprite2D") as Sprite2D
@onready var targeting_component: TowerTargetingComponent = get_node_or_null("TargetingComponent") as TowerTargetingComponent
@onready var weapon_component: TowerWeaponComponent = get_node_or_null("WeaponComponent") as TowerWeaponComponent
@onready var upgrade_component: UpgradeComponent = get_node_or_null("UpgradeComponent") as UpgradeComponent
@onready var slow_field_component: Node = get_node_or_null("SlowFieldComponent")

func _ready() -> void:
	add_to_group("tower")
	if tower_data != null:
		configure(tower_data, level)

func configure(data: TowerData, start_level: int = 1) -> void:
	tower_data = data
	level = clampi(start_level, 1, maxi(1, data.levels.size()))

	var level_data: TowerLevelData = _get_level_data(level)
	if level_data == null:
		return

	_apply_range(level_data.tower_range)
	_apply_sprite(level_data.sprite_texture)

	if targeting_component != null and targeting_component.targeting_strategy == null:
		targeting_component.targeting_strategy = TargetClosest.new()

	if weapon_component != null:
		weapon_component.configure(level_data, projectile_behavior)

	if slow_field_component != null:
		slow_field_component.configure(level_data)

	if upgrade_component != null:
		upgrade_component.set_level(level)

func upgrade() -> void:
	if tower_data == null:
		return
	var next_level: int = mini(level + 1, tower_data.levels.size())
	if next_level == level:
		return
	configure(tower_data, next_level)

func _get_level_data(target_level: int) -> TowerLevelData:
	if tower_data == null or tower_data.levels.is_empty():
		return null

	for candidate: TowerLevelData in tower_data.levels:
		if candidate != null and candidate.level == target_level:
			return candidate

	return tower_data.levels[clampi(target_level - 1, 0, tower_data.levels.size() - 1)]

func _apply_range(tower_range: float) -> void:
	if range_shape == null:
		return

	var circle: CircleShape2D = range_shape.shape as CircleShape2D
	if circle == null:
		circle = CircleShape2D.new()
		range_shape.shape = circle
	circle.radius = tower_range
	queue_redraw()

func _apply_sprite(texture: Texture2D) -> void:
	if sprite == null or texture == null:
		return
	sprite.texture = texture

func _draw() -> void:
	if not debug_draw_range or range_shape == null:
		return
	var circle: CircleShape2D = range_shape.shape as CircleShape2D
	if circle == null:
		return
	draw_arc(Vector2.ZERO, circle.radius, 0.0, TAU, 96, Color(0.8, 0.95, 1.0, 0.45), 1.0)
