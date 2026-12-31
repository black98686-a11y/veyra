extends Node
## Weather system with region weights.

var current_state: int = 0
var cycle_time: float = 0.0

signal weather_changed(state: int)

func _process(delta: float) -> void:
	cycle_time += delta
	if cycle_time >= 60.0:
		cycle_time = 0.0
		current_state = (current_state + 1) % 4
		weather_changed.emit(current_state)

func get_fog_density() -> float:
	match current_state:
		0: return 0.02
		1: return 0.05
		2: return 0.08
		3: return 0.03
		_: return 0.02

func region_weight(region_name: String) -> float:
	match region_name:
		"Ashfall Reach":
			return 0.6
		"Glass Fen":
			return 0.4
		"Frostfall Shelf":
			return 0.5
		"Drowned Market":
			return 0.7
		_:
			return 0.3