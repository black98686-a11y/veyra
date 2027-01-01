class_name MirrorWisp
extends Enemy
## Mirror wisp: floats and fires a short beam; drops starfall_glass.

var respawn_enabled: bool = true
var respawn_delay: float = 25.0
var respawn_time: float = 25.0
var drop_item: String = "starfall_glass"
var loot_table: String = "starfall_glass"
var drops: Array[String] = ["starfall_glass"]

func _ready() -> void:
	super._ready()
	max_health = 20.0
	health = max_health
	move_speed = 2.5
	sight_range = 16.0
	attack_range = 6.0
	state = "idle"

func _physics_process(delta: float) -> void:
	if target == null:
		target = get_tree().get_first_node_in_group("player") as Node3D
	if target == null:
		return
	global_position.y += sin(Time.get_ticks_msec() * 0.005) * 0.003
	super._physics_process(delta)
