extends EnemyState

func physics_update(_delta: float) -> void:
	var enemy: Enemy = _enemy()
	if enemy == null or enemy.is_dead():
		return
	enemy.seek_target(_delta)
