extends TargetingStrategy
class_name TargetClosestPriority

@export var hero_weight: float = 1.0
@export var house_weight: float = 1.0

func pick_target(origin: Node2D, candidates: Array) -> Node2D:
	var best_target: Node2D = null
	var best_score: float = INF

	for candidate: Variant in candidates:
		var candidate_2d: Node2D = candidate as Node2D
		if candidate_2d == null:
			continue

		var target_position: Vector2 = _target_position_for(origin, candidate_2d)
		var score: float = origin.global_position.distance_squared_to(target_position)
		score *= _weight_for(candidate_2d)
		if score < best_score:
			best_score = score
			best_target = candidate_2d

	return best_target

func _target_position_for(origin: Node2D, candidate: Node2D) -> Vector2:
	if candidate.has_method("get_target_position"):
		var position: Variant = candidate.call("get_target_position", origin)
		if typeof(position) == TYPE_VECTOR2:
			return position
	return candidate.global_position

func _weight_for(candidate: Node2D) -> float:
	if candidate.is_in_group("hero"):
		return maxf(0.01, hero_weight)
	if candidate.is_in_group("house"):
		return maxf(0.01, house_weight)
	return 1.0
