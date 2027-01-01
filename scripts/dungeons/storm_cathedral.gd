extends "res://scripts/dungeons/dungeon_root.gd"
## The Storm Cathedral: lightning rod puzzle, wind-push hazard, storm-glass loot.

var lightning_rod_active: bool = true
var wind_push_active: bool = true

func _ready() -> void:
	boss_scene = "res://scenes/bosses/storm_herald.tscn"
	dungeon_name = "Storm Cathedral"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Solve the rods and stop the wind."
	super._ready()

func solve_rods() -> void:
	lightning_rod_active = false

func stop_wind() -> void:
	wind_push_active = false
