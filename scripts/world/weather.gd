class_name WeatherSystem
extends Node
## Cycles weather states on a slow timer and applies them to the sky and fog.

enum State { CLEAR, OVERCAST, RAIN, FOG }

signal weather_changed(state: State)

var current_state: State = State.CLEAR
var _timer: float = 0.0
var cycle_time: float = 120.0

func _process(delta: float) -> void:
	_timer += delta
	if _timer >= cycle_time:
		_timer = 0.0
		current_state = (current_state + 1) % State.size() as State
		weather_changed.emit(current_state)

func get_fog_density() -> float:
	match current_state:
		State.CLEAR: return 0.002
		State.OVERCAST: return 0.006
		State.RAIN: return 0.012
		State.FOG: return 0.025
		_: return 0.002

func get_rain_intensity() -> float:
	return 1.0 if current_state == State.RAIN else 0.0

## Per-region weather weight (ember wind heavier in the Ashfall Reach).
func region_weight(region: String) -> float:
	match region:
		"Ashfall Reach":
			return 0.8
		"Glass Fen":
			return 0.6
		"Frostfall Shelf":
			return 0.5
		"Drowned Market":
			return 0.7
		"Thunder Steppe":
			return 0.9
		"The Lantern Orchard":
			return 0.6
		"The Saltwind Terraces":
			return 0.8
		"The Hollow Observatory":
			return 0.7
		"Starfall Rise":
			return 0.7
		"Black Glass Coast":
			return 0.6
		"The Sable Moor":
			return 0.7
		"The Hollow Choir":
			return 0.8
		"The Cinder Dunes":
			return 0.3
		"The Whisper Marsh":
			return 0.6
		_:
			return 1.0
