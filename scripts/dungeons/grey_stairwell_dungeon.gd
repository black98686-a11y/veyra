extends "res://scripts/dungeons/dungeon_root.gd"
## The Grey Stairwell dungeon: a wet stair cut inside the cliff.

func _ready() -> void:
	dungeon_name = "The Grey Stairwell"
	boss_scene = "res://scenes/bosses/cliff_keeper_nusrat.tscn"
	rooms = ["Entrance", "GreyStair", "GreenChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Cliff Keeper Nusrat"

	super._ready()
