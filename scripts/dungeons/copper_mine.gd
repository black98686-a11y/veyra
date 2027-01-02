extends "res://scripts/dungeons/dungeon_root.gd"
## Copper Mine dungeon: deep dry mine under the terraces.

func _ready() -> void:
	dungeon_name = "Copper Mine"
	boss_scene = "res://scenes/bosses/mine_foreman_zahir.tscn"
	rooms = ["Entrance", "CopperVeins", "WoodenLadders", "FurnaceRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Mine Foreman Zahir"

	super._ready()
