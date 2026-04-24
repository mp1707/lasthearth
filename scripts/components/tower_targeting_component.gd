extends Node
class_name TowerTargetingComponent

@export var range_area_path: NodePath = ^"../RangeArea"
@export var targeting_strategy: TargetingStrategy
@export var candidate_group: StringName = &"enemy"

var _candidates: Array[Node2D] = []

@onready var range_area: Area2D = get_node_or_null(range_area_path) as Area2D

func _ready() -> void:
	if range_area == null:
		push_warning("TowerTargetingComponent: RangeArea nicht gefunden.")
		return

	range_area.body_entered.connect(_on_body_entered)
	range_area.body_exited.connect(_on_body_exited)

	for body: Node2D in range_area.get_overlapping_bodies():
		_try_add_candidate(body)

func pick_target(origin: Node2D) -> Node2D:
	_prune_candidates()
	if _candidates.is_empty():
		return null

	if targeting_strategy != null:
		return targeting_strategy.pick_target(origin, _candidates)

	return _candidates[0]

func clear_candidates() -> void:
	_candidates.clear()

func _on_body_entered(body: Node2D) -> void:
	_try_add_candidate(body)

func _on_body_exited(body: Node2D) -> void:
	_candidates.erase(body)

func _try_add_candidate(body: Node2D) -> void:
	if body == null:
		return
	if not candidate_group.is_empty() and not body.is_in_group(candidate_group):
		return
	if _candidates.has(body):
		return
	_candidates.append(body)

func _prune_candidates() -> void:
	for index: int in range(_candidates.size() - 1, -1, -1):
		var candidate: Node2D = _candidates[index]
		if not is_instance_valid(candidate):
			_candidates.remove_at(index)
			continue
		if candidate.has_method("is_dead") and candidate.call("is_dead"):
			_candidates.remove_at(index)
			continue
		if range_area != null and not range_area.get_overlapping_bodies().has(candidate):
			_candidates.remove_at(index)
