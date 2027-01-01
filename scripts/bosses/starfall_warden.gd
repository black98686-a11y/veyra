extends "res://scripts/bosses/boss.gd"
## The Starfall Warden: three phases, mirror beam attacks in phase 2, star shard volley in phase 3. Drops starfall_core and 300 coins.

var phase_name: String = "Phase 1"
var beam_hazard_active: bool = false
var star_shard_volley: bool = false
var mirror_beam: bool = false
var unique_drop: String = "starfall_core"
var coin_drop: int = 300
var coins_dropped: int = 300
var drop_coins: int = 300
var coins: int = 300
var music_cue: String = "boss"
var stagger_window: float = 1.4

func _ready() -> void:
	super._ready()
	boss_name = "The Starfall Warden"
	max_health = 420.0
	health = max_health
	if has_node("/root/AudioDirector"):
		get_node("/root/AudioDirector").play_track(music_cue)

func take_damage(amount: float) -> void:
	super.take_damage(amount)
	_update_phase()
	if health <= 0.0:
		_drop_loot()
	if has_node("/root/AudioDirector") and phase > 1 and health > 0.0:
		get_node("/root/AudioDirector").play_at(&"boss_phase_change", global_position)

func _update_phase() -> void:
	var ratio := get_health_ratio()
	if ratio > 0.66:
		phase = 1
	elif ratio > 0.33:
		phase = 2
	else:
		phase = 3
	match phase:
		1: phase_name = "Phase 1"
		2: phase_name = "Phase 2"
		3: phase_name = "Phase 3"
	beam_hazard_active = phase >= 2
	mirror_beam = phase >= 2
	star_shard_volley = phase >= 3

func run_phase(p: int) -> void:
	phase = clampi(p, 1, 3)
	match phase:
		1: health = max_health
		2: health = max_health * 0.6
		3: health = max_health * 0.3
	_update_phase()

func run_pattern(pattern_name: String) -> void:
	current_pattern = pattern_name
	match pattern_name:
		"mirror_beam":
			mirror_beam = true
			start_stagger(1.2)
		"star_shard_volley":
			star_shard_volley = true
			start_stagger(1.5)
		"star_beam":
			start_stagger(1.2)
		"mirror_sweep":
			start_stagger(1.4)
		_:
			start_stagger(stagger_window)

func _drop_loot() -> void:
	# Drop starfall_core and 300 coins (visual markers).
	if has_node("/root/InventoryManager"):
		get_node("/root/InventoryManager").add_item("starfall_core", 1)
		get_node("/root/InventoryManager").add_item("coins", 300)
