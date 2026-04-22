extends Area2D
class_name PickupMagnetComponent

@export var pull_speed: float = 220.0
@export var stop_distance: float = 10.0

var _tracked_pickups: Array[Node2D] = []

func _ready() -> void:
	area_entered.connect(_on_area_entered)
	area_exited.connect(_on_area_exited)

func _physics_process(delta: float) -> void:
	var magnet_center: Vector2 = global_position
	var i: int = _tracked_pickups.size() - 1
	while i >= 0:
		var pickup: Node2D = _tracked_pickups[i]
		if pickup == null or not is_instance_valid(pickup):
			_tracked_pickups.remove_at(i)
			i -= 1
			continue

		var to_center: Vector2 = magnet_center - pickup.global_position
		var distance: float = to_center.length()
		if distance > stop_distance:
			pickup.global_position += to_center.normalized() * pull_speed * delta
		i -= 1

func _on_area_entered(area: Area2D) -> void:
	if not area.is_in_group("pickup"):
		return
	var pickup: Node2D = area as Node2D
	if pickup == null:
		return
	if _tracked_pickups.has(pickup):
		return
	_tracked_pickups.append(pickup)

func _on_area_exited(area: Area2D) -> void:
	var pickup: Node2D = area as Node2D
	if pickup == null:
		return
	_tracked_pickups.erase(pickup)
