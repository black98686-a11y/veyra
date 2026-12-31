class_name ShardCrawler
extends Enemy
## Shard crawler: Glass Deep enemy, drops tideglass, respawns.

var respawn_enabled: bool = true
var respawn_delay: float = 30.0
var respawn_time: float = 30.0

func _ready() -> void:
	super._ready()
	max_health = 30.0
	health = max_health
	move_speed = 3.5
	sight_range = 14.0
	attack_range = 1.6
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	super._physics_process(delta)