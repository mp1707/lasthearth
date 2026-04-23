extends HeroState

func enter(_data: Dictionary = {}) -> void:
	var hero: Hero = _hero()
	if hero == null:
		return
	hero.set_controls_enabled(false)

func handle_input(_event: InputEvent) -> void:
	pass
