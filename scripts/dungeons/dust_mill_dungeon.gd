extends "res://scripts/dungeons/dungeon_root.gd"
## The Dust Mill dungeon: old windmill with a deep shaft under the steppe.

func _ready() -> void:
	dungeon_name = "The Dust Mill"
	boss_scene = "res://scenes/bosses/mill_keeper_farid.tscn"
	rooms = ["Entrance", "DustShaft", "SailChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Mill Keeper Farid"

	super._ready()
