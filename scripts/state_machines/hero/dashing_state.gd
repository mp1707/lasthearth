extends HeroState

func update(_delta: float) -> void:
	var hero: Hero = _hero()
	if hero == null:
		return
	if hero.is_dashing():
		hero.play_move_animation()
		return
	if hero.is_moving():
		request_transition(&"MOVING")
	else:
		request_transition(&"IDLE")
