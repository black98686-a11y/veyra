extends Node3D
## The Hollow Choir: pale limestone hills full of wind-carved arches that hum in the wind.

const REGION_NAME: String = "The Hollow Choir"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = []

signal region_entered
signal region_unlocked

func _ready() -> void:
	add_to_group("regions")
	add_to_group("hollow_choir")
	_build_fast_travel_point()

func _build_fast_travel_point() -> void:
	var ftp := Node3D.new()
	ftp.name = "FastTravelPoint"
	ftp.add_to_group("fast_travel_points")
	ftp.set_meta("unlocked", false)
	add_child(ftp)

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()
	unlock_fast_travel()

func unlock_fast_travel() -> void:
	for c in get_children():
		if c.is_in_group("fast_travel_points"):
			c.set_meta("unlocked", true)
