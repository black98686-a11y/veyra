extends Node3D
## The Sunken Crown Spire: a drowned spire rising from the sea, beacon puzzle at its crown.

const REGION_NAME: String = "Sunken Crown Spire"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.SPIRE_PATH.duplicate()
var storm_timer: float = 0.0

signal region_entered
signal region_unlocked

func _ready() -> void:
	add_to_group("regions")
	add_to_group("sunken_crown_spire")

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()