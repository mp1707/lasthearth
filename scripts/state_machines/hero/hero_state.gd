extends State
class_name HeroState

func _hero() -> Hero:
	return machine.get_parent() as Hero

func handle_input(event: InputEvent) -> void:
	if not event.is_action_pressed("attack"):
		return
	if machine == null or not machine.has_state(&"ATTACKING"):
		return

	var hero: Hero = _hero()
	if hero == null:
		return
	if not hero.can_start_attack():
		return

	request_transition(&"ATTACKING")
