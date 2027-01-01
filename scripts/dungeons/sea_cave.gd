extends "res://scripts/dungeons/dungeon_root.gd"
## Sea cave beneath the coastal village: tide chamber, air pocket, boss room.

func _ready() -> void:
	boss_scene = "res://scenes/bosses/cinder_warden.tscn"
	super._ready()
	dungeon_name = "Sea Cave"
	rooms = ["Entrance", "TideChamber", "AirPocket", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
