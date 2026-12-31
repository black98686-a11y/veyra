extends "res://scripts/bosses/boss.gd"
## Final Crown Warden: bigger form, four phases, arena hazards, lantern drain.

var phase_name: String = "Phase 1"
var lantern_drain: float = 0.0
var arena_hazard_active: bool = false

func _ready() -> void:
	super._ready()
	boss_name = "Crown Warden Final"
	max_health = 400.0
	health = max_health

func take_damage(amount: float) -> void:
	super.take_damage(amount)
	_update_phase()
	if has_node("/root/AudioDirector") and phase > 1:
		get_node("/root/AudioDirector").play_at(&"boss_phase_change", global_position)

func _update_phase() -> void:
	var ratio := get_health_ratio()
	if ratio > 0.75:
		phase = 1
	elif ratio > 0.5:
		phase = 2
	elif ratio > 0.25:
		phase = 3
	else:
		phase = 4
	match phase:
		1: phase_name = "Phase 1"
		2: phase_name = "Phase 2"
		3: phase_name = "Phase 3"
		4: phase_name = "Phase 4"
	arena_hazard_active = phase >= 3
	lantern_drain = 0.5 * (phase - 1)

func run_phase(p: int) -> void:
	phase = clampi(p, 1, 4)
	match phase:
		1: health = max_health
		2: health = max_health * 0.6
		3: health = max_health * 0.35
		4: health = max_health * 0.1
	_update_phase()

func drain_lantern(player, delta: float) -> void:
	if player != null and "lantern_charge" in player:
		player.lantern_charge = maxf(player.lantern_charge - lantern_drain * delta * 10.0, 0.0)
