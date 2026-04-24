extends MovementStrategy
class_name StraightLine

func get_velocity(origin: Node2D, target: Node2D, speed: float) -> Vector2:
	if origin == null or target == null:
		return Vector2.ZERO
	var direction: Vector2 = (target.global_position - origin.global_position).normalized()
	return direction * speed
