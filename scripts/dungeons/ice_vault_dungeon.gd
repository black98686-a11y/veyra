extends "res://scripts/dungeons/dungeon_root.gd"
## The Ice Vault dungeon: deepest cut of the quarry, frozen walls.

func _ready() -> void:
	dungeon_name = "The Ice Vault"
	boss_scene = "res://scenes/bosses/quarry_warden_tarek.tscn"
	rooms = ["Entrance", "FrozenCut", "LampChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Quarry Warden Tarek"

	super._ready()
