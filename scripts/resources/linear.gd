extends ProjectileBehavior
class_name Linear

func step(projectile: Node2D, direction: Vector2, speed: float, delta: float) -> void:
	if projectile == null:
		return
	projectile.global_position += direction.normalized() * speed * delta
