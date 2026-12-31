class_name MistLurker
extends Enemy
## Mist lurker: slow, heavy hits.

func _ready() -> void:
	super._ready()
	max_health = 50.0
	health = max_health
	move_speed = 2.5
	sight_range = 12.0
	attack_range = 2.2
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	# Slow but steady chase.
	if state == "chase":
		move_speed = 3.0
	super._physics_process(delta)