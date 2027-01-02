extends "res://scripts/dungeons/dungeon_root.gd"
## Boiling Deep dungeon: hot cave under the basin.

func _ready() -> void:
	dungeon_name = "Boiling Deep"
	boss_scene = "res://scenes/bosses/steam_keeper_rafq.tscn"
	rooms = ["Entrance", "SteamTunnels", "OrangePools", "ChimneyRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Steam Keeper Rafiq"

	super._ready()
