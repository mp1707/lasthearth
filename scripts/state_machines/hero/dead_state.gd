extends HeroState

func enter(_data: Dictionary = {}) -> void:
	var hero: Hero = _hero()
	if hero == null:
		return
	hero.finish_attack()
	hero.set_controls_enabled(false)
	hero.play_dead_animation()

func handle_input(_event: InputEvent) -> void:
	pass
