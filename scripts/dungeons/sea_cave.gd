extends "res://scripts/dungeons/dungeon.gd"
## Sea cave under the coastal village: water, tide timing, air pockets.

func _ready() -> void:
	super._ready()
	dungeon_name = "Sea Cave"
	rooms = ["Entrance", "TideChamber", "AirPocket", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
