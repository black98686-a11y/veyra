extends "res://scripts/bosses/boss.gd"
## Sea cave boss: tide caller.

func _ready() -> void:
	super._ready()
	boss_name = "Tide Caller"
	max_health = 180.0
	health = max_health

func run_pattern(pattern_name: String) -> void:
	current_pattern = pattern_name
	match pattern_name:
		"wave_slam":
			start_stagger(1.2)
		"water_spout":
			start_stagger(1.0)
		"tide_charge":
			start_stagger(1.5)
		_:
			start_stagger(1.0)
