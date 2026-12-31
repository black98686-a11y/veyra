class_name ShoreCrawler
extends Enemy
## Charges at the player.

func _ready() -> void:
	super._ready()
	max_health = 30.0
	health = max_health
	move_speed = 5.0
	sight_range = 12.0
	attack_range = 1.5
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	var dist: float = global_position.distance_to(target.global_position)
	# Charge: speed boost when closing in.
	if state == "chase" and dist < sight_range * 0.6:
		move_speed = 8.0
	else:
		move_speed = 5.0
	super._physics_process(delta)
