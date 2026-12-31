extends Node3D
## Crown Spire: final area with three ascending rings.

var rings: Array = []
var current_ring: int = 0
var final_trigger_reached: bool = false
var wind_push: Vector3 = Vector3(0.0, 0.0, 0.0)

signal ring_reached(index: int)
signal final_triggered

func _ready() -> void:
	add_to_group("crown_spire")
	_build_rings()

func _build_rings() -> void:
	for i in 3:
		rings.append({"index": i, "visited": false, "platforms": i + 3})

func walk_ring(index: int) -> bool:
	if index < 0 or index >= rings.size():
		return false
	rings[index]["visited"] = true
	current_ring = index
	ring_reached.emit(index)
	if index == rings.size() - 1:
		reach_final_trigger()
	return true

func reach_final_trigger() -> bool:
	final_trigger_reached = true
	final_triggered.emit()
	return true

func all_rings_visited() -> bool:
	for r in rings:
		if not r["visited"]:
			return false
	return true

func apply_wind(player: Node3D, delta: float) -> void:
	wind_push = Vector3(2.0, 0.0, 0.0) * delta
