extends TargetingStrategy
class_name TargetFirstInRange

func pick_target(from: Node2D, candidates: Array[Node2D]) -> Node2D:
	_ = from
	for candidate: Node2D in candidates:
		if candidate != null:
			return candidate
	return null
