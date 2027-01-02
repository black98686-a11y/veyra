extends "res://scripts/dungeons/dungeon_root.gd"
## Reedwater Sink dungeon: drowned shrine, rising water, mud pools.

func _ready() -> void:
	dungeon_name = "Reedwater Sink"
	boss_scene = "res://scenes/bosses/reedwater_sink_boss.tscn"
	rooms = ["Entrance", "MudHall", "ShrineChamber", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat the Marsh Caller"

	super._ready()