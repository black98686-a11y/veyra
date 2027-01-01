extends "res://scripts/dungeons/dungeon_root.gd"
## The Mirror Hollow: rising water hazard, lily loot.

var water_level: float = 0.0
var water_rising: bool = true
var lily_loot: bool = true

func _ready() -> void:
	boss_scene = "res://scenes/bosses/fen_widow.tscn"
	dungeon_name = "Mirror Hollow"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Keep above the rising water."
	super._ready()

func raise_water(amount: float) -> void:
	water_level += amount

func lower_water(amount: float) -> void:
	water_level = maxf(0.0, water_level - amount)
