extends HeroState

func update(_delta: float) -> void:
	var hero: Hero = _hero()
	if hero == null:
		return
	if hero.is_dashing():
		request_transition(&"DASHING")
		return
	if not hero.is_moving():
		request_transition(&"IDLE")
