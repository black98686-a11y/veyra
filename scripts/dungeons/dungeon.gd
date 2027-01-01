extends Node3D
## Base dungeon: rooms, entrance, exit.

class_name VeyraDungeon

var dungeon_name: String = "Dungeon"
var rooms: Array[String] = []
var entrance_pos: Vector3 = Vector3.ZERO
var exit_pos: Vector3 = Vector3.ZERO
var boss_scene: String = ""
var enemy_scenes: Array[String] = ["res://scenes/enemies/mirror_wisp.tscn", "res://scenes/enemies/lens_crawler.tscn"]
var dungeon_objective: String = "Defeat the boss"

func _ready() -> void:
	add_to_group("dungeons")

func get_rooms() -> Array[String]:
	return rooms
