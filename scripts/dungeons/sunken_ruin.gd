extends "res://scripts/dungeons/dungeon_root.gd"
## Sunken ruin near the fifth beacon: collapsing floors, dark puzzle room.

func _ready() -> void:
	boss_scene = "res://scenes/bosses/sunken_ruin_boss.tscn"
	dungeon_name = "Sunken Ruin"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Cross the collapsing floors."
	super._ready()
