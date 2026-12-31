class_name GlassWisp
extends Enemy
## Glass wisp: Glass Deep enemy, drops stormglass, respawns.

var respawn_enabled: bool = true
var respawn_delay: float = 25.0
var respawn_time: float = 25.0

func _ready() -> void:
	super._ready()
	max_health = 22.0
	health = max_health
	move_speed = 3.0
	sight_range = 16.0
	attack_range = 2.0
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	global_position.y += sin(Time.get_ticks_msec() * 0.005) * 0.003
	super._physics_process(delta)