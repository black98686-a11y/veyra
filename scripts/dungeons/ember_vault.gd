extends "res://scripts/dungeons/dungeon_root.gd"
## The Ember Vault: fire hazards, timed gate, ember loot.

var fire_hazard_active: bool = true
var timed_gate_open: bool = false
var timed_gate_seconds: float = 12.0

func _ready() -> void:
	boss_scene = "res://scenes/bosses/cinder_warden.tscn"
	dungeon_name = "Ember Vault"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Cross the fire and defeat the warden."
	super._ready()

func open_timed_gate() -> void:
	timed_gate_open = true

func close_timed_gate() -> void:
	timed_gate_open = false
