extends TargetingStrategy
class_name TargetClosest

func pick_target(origin: Node2D, candidates: Array) -> Node2D:
	if candidates.is_empty():
		return null

	var closest: Node2D = null
	var best_dist_sq: float = INF

	for candidate: Variant in candidates:
		var candidate_2d: Node2D = candidate as Node2D
		if candidate_2d == null:
			continue
		var dist_sq: float = origin.global_position.distance_squared_to(candidate_2d.global_position)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			closest = candidate_2d

	return closest
