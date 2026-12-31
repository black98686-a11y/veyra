class_name SaltWisp
extends Enemy
## Salt wisp: floats over water and drops fuel.

func _ready() -> void:
	super._ready()
	max_health = 18.0
	health = max_health
	move_speed = 3.0
	sight_range = 14.0
	attack_range = 2.0
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	global_position.y += sin(Time.get_ticks_msec() * 0.004) * 0.0015
	super._physics_process(delta)