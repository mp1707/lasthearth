extends HeroState

@export var hurt_duration: float = 0.2

var _timer: float = 0.0

func enter(_data: Dictionary = {}) -> void:
	_timer = hurt_duration

func update(delta: float) -> void:
	var hero: Hero = _hero()
	if hero == null:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	if hero.is_dashing():
		request_transition(&"DASHING")
	elif hero.is_moving():
		request_transition(&"MOVING")
	else:
		request_transition(&"IDLE")

func handle_input(_event: InputEvent) -> void:
	pass
