extends "res://scripts/dungeons/dungeon_root.gd"
## Cinder Conservatory dungeon: old glasshouse over a hot spring.

func _ready() -> void:
	dungeon_name = "Cinder Conservatory"
	boss_scene = "res://scenes/bosses/gardener_vesh.tscn"
	rooms = ["Entrance", "SteamRoom", "GlassRoof", "BurningVault"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Gardener Vesh"

	super._ready()
