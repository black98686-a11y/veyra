extends "res://scripts/bosses/boss.gd"
## Sunken ruin boss: crown warden.

func _ready() -> void:
	super._ready()
	boss_name = "Crown Warden"
	max_health = 220.0
	health = max_health

func run_pattern(pattern_name: String) -> void:
	current_pattern = pattern_name
	match pattern_name:
		"ruin_smash":
			start_stagger(1.2)
		"shadow_bolt":
			start_stagger(1.0)
		"collapse":
			start_stagger(1.6)
		_:
			start_stagger(1.0)
