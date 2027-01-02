extends "res://scripts/dungeons/dungeon_root.gd"
## The Amber Pool dungeon: a deep warm pool under the reeds.

func _ready() -> void:
	dungeon_name = "The Amber Pool"
	boss_scene = "res://scenes/bosses/pool_keeper_mahin.tscn"
	rooms = ["Entrance", "AmberPool", "GlowChamber"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Pool Keeper Mahin"

	super._ready()
