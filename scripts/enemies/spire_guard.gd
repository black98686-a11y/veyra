class_name SpireGuard
extends Enemy
## Spire guard: holds the spire steps and drops tideglass.

func _ready() -> void:
	super._ready()
	max_health = 50.0
	health = max_health
	move_speed = 4.0
	sight_range = 12.0
	attack_range = 1.8
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	var dist: float = global_position.distance_to(target.global_position)
	if state == "chase" and dist < sight_range * 0.5:
		move_speed = 7.0
	else:
		move_speed = 4.0
	super._physics_process(delta)