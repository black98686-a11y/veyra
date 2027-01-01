extends "res://scripts/dungeons/dungeon_root.gd"
## Sunken ruin near the fifth beacon: collapsing floors, dark puzzle room.

func _ready() -> void:
	boss_scene = "res://scenes/bosses/cinder_warden.tscn"
	super._ready()
	dungeon_name = "Sunken Ruin"
	rooms = ["Entrance", "CollapsedHall", "PuzzleRoom", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
