class_name FenStalker
extends Enemy
## Fen stalker: ambushes from reeds.

func _ready() -> void:
	super._ready()
	max_health = 35.0
	health = max_health
	move_speed = 4.5
	sight_range = 10.0
	attack_range = 1.8
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	var dist: float = global_position.distance_to(target.global_position)
	if state == "idle" and dist < 6.0:
		state = "chase"
		move_speed = 7.0
	super._physics_process(delta)