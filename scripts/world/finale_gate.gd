extends Node3D
## Finale gate at the Spire top: locked until all six regions are cleared.

class_name FinaleGate

var gate_name: String = "Finale Gate"
var regions_required: int = 6
var cleared_regions: Array[String] = []
var regions_cleared: Array[String] = []
var is_locked: bool = true
var locked: bool = true

func _ready() -> void:
	add_to_group("gates")
	_refresh_lock()

func _refresh_lock() -> void:
	is_locked = cleared_regions.size() < regions_required
	locked = is_locked

func set_cleared_regions(regions: Array) -> void:
	cleared_regions.clear()
	regions_cleared.clear()
	for r in regions:
		cleared_regions.append(String(r))
		regions_cleared.append(String(r))
	_refresh_lock()

func set_regions_cleared(regions: Array) -> void:
	set_cleared_regions(regions)

func try_unlock(regions: Array = []) -> bool:
	if regions.size() > 0:
		set_cleared_regions(regions)
	if not is_locked:
		unlock()
		return true
	return false

func can_unlock(regions: Array = []) -> bool:
	if regions.size() > 0:
		var tmp: Array[String] = []
		for r in regions:
			tmp.append(String(r))
		return tmp.size() >= regions_required
	return cleared_regions.size() >= regions_required

func unlock() -> void:
	is_locked = false
	locked = false

func lock() -> void:
	is_locked = true
	locked = true

func check_regions(regions: Array) -> bool:
	return regions.size() >= regions_required