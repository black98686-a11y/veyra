extends Node3D
## The Frostfall Shelf: a frozen coastline east of the shore.

const REGION_NAME: String = "Frostfall Shelf"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.FROSTFALL_PATH.duplicate()

signal region_entered
signal region_unlocked

func _ready() -> void:
	add_to_group("regions")
	add_to_group("frostfall_shelf")

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()