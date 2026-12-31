extends Node3D
## The Ashfall Reach: a burnt highland zone north of the shore.

const REGION_NAME: String = "Ashfall Reach"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.ASHFALL_PATH.duplicate()

signal region_entered
signal region_unlocked

func _ready() -> void:
	add_to_group("regions")
	add_to_group("ashfall_reach")

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()