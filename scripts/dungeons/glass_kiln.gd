extends "res://scripts/dungeons/dungeon_root.gd"
## Glass Kiln dungeon: furnaces, cracked floors, cooling hall.

func _ready() -> void:
	dungeon_name = "Glass Kiln"
	boss_scene = "res://scenes/bosses/glass_kiln_boss.tscn"
	rooms = ["Entrance", "FurnaceHall", "CoolingHall", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat the Kiln Warden"

	super._ready()
