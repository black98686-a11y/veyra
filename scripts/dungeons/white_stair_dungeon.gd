extends "res://scripts/dungeons/dungeon_root.gd"
## The White Stair dungeon: stone stair inside the plateau.

func _ready() -> void:
	dungeon_name = "The White Stair"
	boss_scene = "res://scenes/bosses/stair_keeper_ashraf.tscn"
	rooms = ["Entrance", "StoneStair", "LanternChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Stair Keeper Ashraf"

	super._ready()
