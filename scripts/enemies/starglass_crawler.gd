class_name StarglassCrawler
extends Enemy
## Starglass crawler: observatory enemy, drops starglass, respawns.

var respawn_enabled: bool = true
var respawn_delay: float = 30.0
var respawn_time: float = 30.0

func _ready() -> void:
	super._ready()
	max_health = 48.0
	health = max_health
	move_speed = 4.0
	sight_range = 14.0
	attack_range = 1.7
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	var dist: float = global_position.distance_to(target.global_position)
	if state == "chase" and dist < sight_range * 0.5:
		move_speed = 6.2
	else:
		move_speed = 4.0
	super._physics_process(delta)
