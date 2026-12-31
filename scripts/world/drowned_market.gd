extends Node3D
## The Drowned Market: a half-sunk city district on the coast.

const REGION_NAME: String = "Drowned Market"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.DROWNED_PATH.duplicate()
var tide_timer: float = 0.0

signal region_entered
signal region_unlocked
signal tide_changed(high: bool)

func _ready() -> void:
	add_to_group("regions")
	add_to_group("drowned_market")

func _process(delta: float) -> void:
	tide_timer += delta
	if tide_timer >= 60.0:
		tide_timer = 0.0
		tide_changed.emit(true)

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()