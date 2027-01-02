extends "res://scripts/dungeons/dungeon_root.gd"
## Rootfall Warren dungeon: roots and hollows under the Russet Wood.

func _ready() -> void:
	dungeon_name = "Rootfall Warren"
	boss_scene = "res://scenes/bosses/warden_of_roots_oghma.tscn"
	rooms = ["Entrance", "RootTunnels", "HollowChamber", "HeartChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Warden of Roots Oghma"

	super._ready()
