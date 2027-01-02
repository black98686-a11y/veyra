extends "res://scripts/dungeons/dungeon_root.gd"
## Glaze Hollow dungeon: ice cave under the White Scarp.

func _ready() -> void:
	dungeon_name = "Glaze Hollow"
	boss_scene = "res://scenes/bosses/ice_warden_sigrun.tscn"
	rooms = ["Entrance", "FrozenLedges", "BlueIceChamber", "ColdShaft"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Ice Warden Sigrun"

	super._ready()
