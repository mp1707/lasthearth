extends EnemyState

func enter(_data: Dictionary = {}) -> void:
	var enemy: Enemy = _enemy()
	if enemy == null:
		return
	enemy.stop_movement()
