extends TargetingStrategy
class_name TargetFirstInRange

func pick_target(origin: Node2D, candidates: Array) -> Node2D:
	_ = origin
	for candidate: Variant in candidates:
		var candidate_2d: Node2D = candidate as Node2D
		if candidate_2d != null:
			return candidate_2d
	return null
