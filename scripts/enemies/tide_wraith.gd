class_name TideWraith
extends Enemy
## Tide wraith: floats on the tide and drops stormglass.

func _ready() -> void:
	super._ready()
	max_health = 24.0
	health = max_health
	move_speed = 3.2
	sight_range = 16.0
	attack_range = 2.2
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	global_position.y += sin(Time.get_ticks_msec() * 0.004) * 0.002
	super._physics_process(delta)