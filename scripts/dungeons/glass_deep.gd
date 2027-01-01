extends "res://scripts/dungeons/dungeon_root.gd"
## The Glass Deep: light-and-mirror puzzle, falling-shard hazard, spire-glass loot.

var mirror_puzzle_solved: bool = false
var light_mirror_puzzle_solved: bool = false
var shard_hazard_active: bool = true
var falling_shard_hazard: bool = true
var shards_fallen: int = 0

func _ready() -> void:
	boss_scene = "res://scenes/bosses/last_warden.tscn"
	dungeon_name = "The Glass Deep"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Solve the mirror puzzle; avoid falling shards."
	super._ready()

func solve_mirror_puzzle() -> void:
	mirror_puzzle_solved = true
	light_mirror_puzzle_solved = true

func solve_light_mirror_puzzle() -> void:
	solve_mirror_puzzle()

func trigger_shard_hazard() -> void:
	shard_hazard_active = true
	falling_shard_hazard = true

func disable_shard_hazard() -> void:
	shard_hazard_active = false
	falling_shard_hazard = false

func fall_shard() -> void:
	shards_fallen += 1
