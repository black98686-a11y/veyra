extends "res://scripts/dungeons/dungeon_root.gd"
## The Mirror Well dungeon: dry well under the salt lake.

func _ready() -> void:
	dungeon_name = "The Mirror Well"
	boss_scene = "res://scenes/bosses/well_keeper_shirin.tscn"
	rooms = ["Entrance", "DryWell", "SaltChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Well Keeper Shirin"

	super._ready()
