extends CharacterBody3D
## Base boss: phases, attack patterns, stagger window, health bar.

class_name VeyraBoss

signal phase_changed(phase: int)
signal staggered
signal died

var boss_name: String = "Boss"
var max_health: float = 200.0
var health: float = 200.0
var phase: int = 1
var is_staggered: bool = false
var stagger_timer: float = 0.0
var current_pattern: String = ""
var health_bar

func _ready() -> void:
	add_to_group("bosses")
	if has_node("/root/AudioDirector"):
		get_node("/root/AudioDirector").play_track("boss")

func take_damage(amount: float) -> void:
	if is_staggered:
		amount *= 2.0
	health -= amount
	if health <= max_health * 0.5 and phase == 1:
		phase = 2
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

func start_stagger(duration: float = 2.0) -> void:
	is_staggered = true
	stagger_timer = duration
	staggered.emit()

func _physics_process(delta: float) -> void:
	if is_staggered:
		stagger_timer -= delta
		if stagger_timer <= 0.0:
			is_staggered = false

func run_pattern(pattern_name: String) -> void:
	current_pattern = pattern_name
	start_stagger(1.5)

func get_health_ratio() -> float:
	return health / max_health
