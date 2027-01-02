extends "res://scripts/dungeons/dungeon_root.gd"
## Sunken Steps dungeon: broken stone stairs on the sea floor.

func _ready() -> void:
	dungeon_name = "The Sunken Steps"
	boss_scene = "res://scenes/bosses/warden_of_deep_nahid.tscn"
	rooms = ["Entrance", "BrokenStairs", "JellyLamps"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Warden of the Deep Nahid"

	super._ready()
