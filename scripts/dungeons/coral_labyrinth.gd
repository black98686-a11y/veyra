extends "res://scripts/dungeons/dungeon_root.gd"
## Coral Labyrinth dungeon: twisting coral tunnels under the reef.

func _ready() -> void:
	dungeon_name = "Coral Labyrinth"
	boss_scene = "res://scenes/bosses/reef_matron_osea.tscn"
	rooms = ["Entrance", "CoralTunnels", "AirPocket", "Grotto"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Reef Matron Osea"

	super._ready()
