extends Node3D
## The Thunder Steppe: a wide grass steppe under a permanent electric storm.

const REGION_NAME: String = "Thunder Steppe"

var region_name: String = REGION_NAME
var is_unlocked: bool = false
var safe_path: Array[Vector2] = WorldLayout.THUNDER_PATH.duplicate()
var storm_timer: float = 0.0

signal region_entered
signal region_unlocked
signal storm_changed(active: bool)

func _ready() -> void:
	add_to_group("regions")
	add_to_group("thunder_steppe")

func _process(delta: float) -> void:
	storm_timer += delta
	if storm_timer >= 45.0:
		storm_timer = 0.0
		storm_changed.emit(true)

func unlock() -> void:
	if is_unlocked:
		return
	is_unlocked = true
	region_unlocked.emit()

func enter() -> void:
	region_entered.emit()
	unlock()