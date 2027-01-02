extends "res://scripts/bosses/boss.gd"
## Fen Vault boss: Fen Mother Shirin, three phases, unique drop.

var unique_drop: String = "fen_pearl"

func _ready() -> void:
	super._ready()
	boss_name = "Fen Mother Shirin"
	max_health = 275.0
	health = max_health

func take_damage(amount: float, _source: Node = null) -> void:
	if is_staggered:
		amount *= 2.0
	health -= amount
	if health <= max_health * 0.66 and phase == 1:
		phase = 2
		if has_node("/root/AudioDirector"):
			get_node("/root/AudioDirector").play_at(&"boss_phase_change", global_position)
		phase_changed.emit(phase)
	if health <= max_health * 0.33 and phase == 2:
		phase = 3
		if has_node("/root/AudioDirector"):
			get_node("/root/AudioDirector").play_at(&"boss_phase_change", global_position)
		phase_changed.emit(phase)
	if health <= 0.0:
		if has_node("/root/AudioDirector"):
			get_node("/root/AudioDirector").play_at(&"boss_roar", global_position)
			get_node("/root/AudioDirector").stop_music()
		health = 0.0
		died.emit()
		queue_free()

func run_pattern(pattern_name: String) -> void:
	current_pattern = pattern_name
	match pattern_name:
		"deep_water":
			start_stagger(1.2)
		"reed_bind":
			start_stagger(1.3)
		"bell_pulse":
			start_stagger(1.5)
		_:
			start_stagger(1.0)
