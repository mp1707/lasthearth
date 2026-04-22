extends CharacterBody2D
class_name Hero

@onready var movement_component: MovementComponent = get_node("MovementComponent")
@onready var hitbox_component: HitboxComponent = get_node("HitboxComponent")
@onready var health_component: HealthComponent = get_node("HealthComponent")
@onready var state_machine: StateMachine = get_node_or_null("StateMachine")

func _ready() -> void:
	movement_component.i_frames_started.connect(_on_i_frames_started)
	movement_component.i_frames_ended.connect(_on_i_frames_ended)
	health_component.died.connect(_on_died)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("dash"):
		movement_component.try_dash()

func is_moving() -> bool:
	return movement_component.get_move_velocity().length_squared() > 0.0001

func is_dashing() -> bool:
	return movement_component.is_dashing()

func set_controls_enabled(value: bool) -> void:
	movement_component.set_input_enabled(value)

func _on_i_frames_started(_duration: float) -> void:
	hitbox_component.set_invincible(true)

func _on_i_frames_ended() -> void:
	hitbox_component.set_invincible(false)

func _on_died(_source: Node) -> void:
	set_controls_enabled(false)
	if state_machine != null:
		state_machine.transition_to(&"DEAD")
	if has_node("/root/EventBus"):
		var bus: EventBusSingleton = get_node("/root/EventBus")
		bus.hero_died.emit()
