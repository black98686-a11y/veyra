extends OmniLight3D
## Soft flicker for lantern posts and the campfire.

@export var base_energy: float = 0.0
@export var flicker_amount: float = 0.12

var _time: float = 0.0
var _phase: float = 0.0


func _ready() -> void:
	if base_energy <= 0.0:
		base_energy = light_energy
	_phase = randf() * TAU


func _process(delta: float) -> void:
	_time += delta
	var wave: float = sin(_time * 7.3 + _phase) * 0.6 + sin(_time * 15.1 + _phase * 1.7) * 0.4
	light_energy = base_energy * (1.0 + wave * flicker_amount)
