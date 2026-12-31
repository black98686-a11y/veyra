extends Node3D
## The Glass Fen: a mirror marsh south of the shore.

const REGION_NAME: String = "Glass Fen"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.GLASSFEN_PATH.duplicate()

signal region_entered
signal region_unlocked

func _ready() -> void:
	add_to_group("regions")
	add_to_group("glass_fen")

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()