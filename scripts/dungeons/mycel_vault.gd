extends "res://scripts/dungeons/dungeon_root.gd"
## Mycel Vault dungeon: glowing fungus cave under the wood.

func _ready() -> void:
	dungeon_name = "Mycel Vault"
	boss_scene = "res://scenes/bosses/spore_mother_oishee.tscn"
	rooms = ["Entrance", "FungusWalls", "SporeClouds", "CapRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Spore Mother Oishee"

	super._ready()
