extends "res://scripts/dungeons/dungeon_root.gd"
## Black glass dungeon: obsidian halls, mirror traps, glass warden.

func _ready() -> void:
	dungeon_name = "Blackglass Deep"
	boss_scene = "res://scenes/bosses/blackglass_deep_boss.tscn"
	rooms = ["Entrance", "GlassHall", "MirrorChamber", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat the Glass Sovereign"

	super._ready()