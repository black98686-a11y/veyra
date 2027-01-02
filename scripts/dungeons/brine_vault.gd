extends "res://scripts/dungeons/dungeon_root.gd"
## Brine Vault dungeon: salt mine under the Salt Waste.

func _ready() -> void:
	dungeon_name = "Brine Vault"
	boss_scene = "res://scenes/bosses/salt_sovereign_asha.tscn"
	rooms = ["Entrance", "WhiteTunnels", "WoodenFrames", "BrineFloor"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Salt Sovereign Asha"

	super._ready()
