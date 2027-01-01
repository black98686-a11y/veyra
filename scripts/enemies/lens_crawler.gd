class_name LensCrawler
extends Enemy
## Lens crawler: crawls fast and charges; drops mirror_shard.

var respawn_enabled: bool = true
var respawn_delay: float = 25.0
var respawn_time: float = 25.0
var drop_item: String = "mirror_shard"
var loot_table: String = "mirror_shard"
var drops: Array[String] = ["mirror_shard"]

func _ready() -> void:
	super._ready()
	max_health = 28.0
	health = max_health
	move_speed = 5.0
	sight_range = 18.0
	attack_range = 1.5
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	super._physics_process(delta)
