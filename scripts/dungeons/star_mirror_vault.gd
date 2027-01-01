extends "res://scripts/dungeons/dungeon_root.gd"
## The Star Mirror Vault: four rooms, a moving star beam hazard, starglass loot.

var star_beam_hazard: bool = true
var beam_timer: float = 0.0
var beam_strength: float = 0.0
var beams_survived: int = 0
var sheltered: bool = false

func _ready() -> void:
	boss_scene = "res://scenes/bosses/starfall_keeper.tscn"
	dungeon_name = "The Star Mirror Vault"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/mirror_wisp.tscn", "res://scenes/enemies/lens_crawler.tscn"]
	dungeon_objective = "Survive the star beam."
	super._ready()

func trigger_star_beam() -> void:
	star_beam_hazard = true
	beam_strength = 1.0

func stop_star_beam() -> void:
	star_beam_hazard = false
	beam_strength = 0.0

func shift_beam(strength: float) -> void:
	beam_strength = clampf(strength, 0.0, 1.0)
	beams_survived += 1

func shelter_from_beam() -> void:
	sheltered = true
	star_beam_hazard = false
