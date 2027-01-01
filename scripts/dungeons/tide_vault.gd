extends "res://scripts/dungeons/dungeon_root.gd"
## The Tide Vault: rising water hazard, hidden side room, pearl-and-driftwood loot.

var water_rising: bool = true
var side_room_hidden: bool = true

func _ready() -> void:
	boss_scene = "res://scenes/bosses/harbour_serpent.tscn"
	dungeon_name = "Tide Vault"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Rise above the tide."
	super._ready()

func reveal_side_room() -> void:
	side_room_hidden = false

func stop_water() -> void:
	water_rising = false
