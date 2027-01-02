extends "res://scripts/dungeons/dungeon_root.gd"
## Drowned Crypt dungeon: stone crypt under the ruins.

func _ready() -> void:
	dungeon_name = "Drowned Crypt"
	boss_scene = "res://scenes/bosses/crypt_keeper_nabil.tscn"
	rooms = ["Entrance", "FloodedSteps", "CarvedDoors", "CandleHall"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Crypt Keeper Nabil"

	super._ready()
