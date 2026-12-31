extends Node3D
## Base dungeon: rooms, entrance, exit.

class_name VeyraDungeon

var dungeon_name: String = "Dungeon"
var rooms: Array[String] = []
var entrance_pos: Vector3 = Vector3.ZERO
var exit_pos: Vector3 = Vector3.ZERO

func _ready() -> void:
	add_to_group("dungeons")

func get_rooms() -> Array[String]:
	return rooms
