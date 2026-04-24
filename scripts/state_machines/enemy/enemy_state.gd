extends State
class_name EnemyState

func _enemy() -> Enemy:
	if machine == null:
		return null
	return machine.get_parent() as Enemy
