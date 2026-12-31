class_name ThunderCrawler
extends Enemy
## Thunder crawler: charges across the steppe and drops iron.

func _ready() -> void:
	super._ready()
	max_health = 40.0
	health = max_health
	move_speed = 5.5
	sight_range = 13.0
	attack_range = 1.6
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	var dist: float = global_position.distance_to(target.global_position)
	if state == "chase" and dist < sight_range * 0.5:
		move_speed = 9.0
	else:
		move_speed = 5.5
	super._physics_process(delta)