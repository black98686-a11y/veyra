extends "res://scripts/dungeons/dungeon_root.gd"
## Sea cave under the coastal village: water, tide timing, air pockets.

func _ready() -> void:
	boss_scene = "res://scenes/bosses/sea_cave_boss.tscn"
	dungeon_name = "Sea Cave"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Time the tide and reach the boss."
	super._ready()
