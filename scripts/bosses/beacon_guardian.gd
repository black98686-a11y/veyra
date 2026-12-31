extends "res://scripts/bosses/boss.gd"
## Smaller guardian at each beacon.

func _ready() -> void:
	super._ready()
	boss_name = "Beacon Guardian"
	max_health = 60.0
	health = max_health

func run_pattern(pattern_name: String) -> void:
	current_pattern = pattern_name
	start_stagger(0.8)
