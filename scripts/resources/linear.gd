extends Resource
class_name Linear

func step(projectile_node: Node2D, direction: Vector2, speed: float, delta: float) -> void:
	if projectile_node == null:
		return
	projectile_node.global_position += direction.normalized() * speed * delta
