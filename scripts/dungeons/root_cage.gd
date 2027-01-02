extends "res://scripts/dungeons/dungeon_root.gd"
## Root Cage dungeon: bamboo tunnel maze under the thicket.

func _ready() -> void:
	dungeon_name = "Root Cage"
	boss_scene = "res://scenes/bosses/bamboo_sovereign_hla.tscn"
	rooms = ["Entrance", "BambooTunnels", "VineHall", "LanternChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Bamboo Sovereign Hla"

	super._ready()
