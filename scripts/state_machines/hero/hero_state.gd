extends State
class_name HeroState

func _hero() -> Hero:
	return machine.get_parent() as Hero
