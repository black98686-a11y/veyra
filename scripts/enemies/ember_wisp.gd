class_name EmberWisp
extends Enemy
## Ember wisp: floats, lights up, drops fuel.

func _ready() -> void:
	super._ready()
	max_health = 25.0
	health = max_health
	move_speed = 4.0
	sight_range = 16.0
	attack_range = 2.5
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	# Float: slight vertical bob.
	global_position.y += sin(Time.get_ticks_msec() * 0.003) * 0.002
	super._physics_process(delta)