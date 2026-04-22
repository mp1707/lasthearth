extends TargetingStrategy
class_name TargetClosest

func pick_target(from: Node2D, candidates: Array[Node2D]) -> Node2D:
	if candidates.is_empty():
		return null

	var closest: Node2D = null
	var best_dist_sq: float = INF

	for candidate: Node2D in candidates:
		if candidate == null:
			continue
		var dist_sq: float = from.global_position.distance_squared_to(candidate.global_position)
		if dist_sq < best_dist_sq:
			best_dist_sq = dist_sq
			closest = candidate

	return closest
