extends "res://scripts/dungeons/dungeon_root.gd"
## The Copper Hollow dungeon: wet cave under the forest roots.

func _ready() -> void:
	dungeon_name = "The Copper Hollow"
	boss_scene = "res://scenes/bosses/hollow_keeper_rafq.tscn"
	rooms = ["Entrance", "CopperPool", "RootChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Hollow Keeper Rafiq"

	super._ready()
