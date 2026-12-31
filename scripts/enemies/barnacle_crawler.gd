class_name BarnacleCrawler
extends Enemy
## Barnacle crawler: clings to walls and drops iron.

func _ready() -> void:
	super._ready()
	max_health = 38.0
	health = max_health
	move_speed = 4.0
	sight_range = 12.0
	attack_range = 1.5
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	super._physics_process(delta)