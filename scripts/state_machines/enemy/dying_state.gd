extends EnemyState

func enter(data: Dictionary = {}) -> void:
	var enemy: Enemy = _enemy()
	if enemy == null:
		return

	var killer: Node = data.get("killer", null) as Node
	enemy.die(killer)
