extends Area2D
class_name GoldPickup

@export var value: int = 1

var _collected: bool = false

func _ready() -> void:
	add_to_group("pickup")
	body_entered.connect(_on_body_entered)

func collect(collector: Node) -> void:
	if _collected:
		return
	if value <= 0:
		call_deferred("queue_free")
		return

	_collected = true
	set_deferred("monitoring", false)
	set_deferred("monitorable", false)

	var economy: Economy = get_node_or_null("/root/EconomySingleton") as Economy
	if economy != null:
		economy.add(value, collector)

	var audio: AudioManager = get_node_or_null("/root/AudioManagerSingleton") as AudioManager
	if audio != null:
		audio.play_sfx(&"gold_pickup")

	call_deferred("queue_free")

func _on_body_entered(body: Node2D) -> void:
	if body == null or not body.is_in_group("hero"):
		return
	collect(body)
