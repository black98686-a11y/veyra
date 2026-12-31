class_name GaleWisp
extends Enemy
## Gale wisp: floats on the wind and drops fuel.

func _ready() -> void:
	super._ready()
	max_health = 20.0
	health = max_health
	move_speed = 3.5
	sight_range = 15.0
	attack_range = 2.0
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	global_position.y += sin(Time.get_ticks_msec() * 0.0035) * 0.002
	super._physics_process(delta)