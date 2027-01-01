extends "res://scripts/dungeons/dungeon_root.gd"
## Bell Hollow dungeon: causeway, bell pit, sunken bellringer.

func _ready() -> void:
	dungeon_name = "Bell Hollow"
	boss_scene = "res://scenes/bosses/bell_hollow_boss.tscn"
	rooms = ["Entrance", "Causeway", "BellPit", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat the Sunken Bellringer"

	super._ready()
