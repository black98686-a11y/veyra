extends "res://scripts/dungeons/dungeon_root.gd"
## Ironshaft Deep dungeon: old mine, rail tracks, broken lifts, flooded lower level.

func _ready() -> void:
	dungeon_name = "Ironshaft Deep"
	boss_scene = "res://scenes/bosses/ironshaft_deep_boss.tscn"
	rooms = ["Entrance", "RailHall", "LiftChamber", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat the Pit Foreman"

	super._ready()
