extends HeroState

var _attack_time_left: float = 0.0

func enter(_data: Dictionary = {}) -> void:
	var hero: Hero = _hero()
	if hero == null:
		return

	_attack_time_left = hero.begin_attack()
	if _attack_time_left <= 0.0:
		transition_to_locomotion()

func update(delta: float) -> void:
	var hero: Hero = _hero()
	if hero == null:
		return

	_attack_time_left = maxf(0.0, _attack_time_left - delta)
	if _attack_time_left > 0.0:
		return

	hero.finish_attack()
	transition_to_locomotion()

func exit() -> void:
	var hero: Hero = _hero()
	if hero == null:
		return
	hero.finish_attack()

func handle_input(_event: InputEvent) -> void:
	pass

func transition_to_locomotion() -> void:
	var hero: Hero = _hero()
	if hero == null:
		return
	if hero.is_dashing():
		request_transition(&"DASHING")
	elif hero.is_moving():
		request_transition(&"MOVING")
	else:
		request_transition(&"IDLE")
