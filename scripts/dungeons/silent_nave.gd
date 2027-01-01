extends "res://scripts/dungeons/dungeon_root.gd"
## Silent Nave dungeon: arch walk, choir pit, hollow cantor.

func _ready() -> void:
	dungeon_name = "Silent Nave"
	boss_scene = "res://scenes/bosses/silent_nave_boss.tscn"
	rooms = ["Entrance", "ArchWalk", "ChoirPit", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat the Hollow Cantor"

	super._ready()
