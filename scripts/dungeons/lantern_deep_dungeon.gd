extends "res://scripts/dungeons/dungeon_root.gd"
## The Lantern Deep dungeon: a sunken shrine under the dark water.

func _ready() -> void:
	dungeon_name = "The Lantern Deep"
	boss_scene = "res://scenes/bosses/fen_keeper_tanvir.tscn"
	rooms = ["Entrance", "SunkenShrine", "LanternHall"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Fen Keeper Tanvir"

	super._ready()
