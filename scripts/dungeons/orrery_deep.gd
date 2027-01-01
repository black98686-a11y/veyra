extends "res://scripts/dungeons/dungeon_root.gd"
## The Orrery Deep: four rooms, a turning mirror beam hazard, a lens puzzle, starfall loot.

var mirror_beam_hazard: bool = true
var star_beam_hazard: bool = true
var beam_timer: float = 0.0
var beam_strength: float = 0.0
var beams_survived: int = 0
var sheltered: bool = false
var lens_turned: bool = false
var lens_rotated: bool = false
var lens_aligned: bool = false
var way_open: bool = false
var boss_door_open: bool = false
var open_way: bool = false

func _ready() -> void:
	boss_scene = "res://scenes/bosses/starfall_warden.tscn"
	dungeon_name = "The Orrery Deep"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/mirror_wisp.tscn", "res://scenes/enemies/lens_crawler.tscn"]
	dungeon_objective = "Align the lens and survive the beam."
	super._ready()

func trigger_mirror_beam() -> void:
	mirror_beam_hazard = true
	star_beam_hazard = true
	beam_strength = 1.0

func trigger_star_beam() -> void:
	trigger_mirror_beam()

func stop_mirror_beam() -> void:
	mirror_beam_hazard = false
	star_beam_hazard = false
	beam_strength = 0.0

func stop_star_beam() -> void:
	stop_mirror_beam()

func shift_beam(strength: float) -> void:
	beam_strength = clampf(strength, 0.0, 1.0)
	beams_survived += 1

func shelter_from_beam() -> void:
	sheltered = true
	mirror_beam_hazard = false
	star_beam_hazard = false

func shelter_from_mirror_beam() -> void:
	shelter_from_beam()

func shelter_from_star_beam() -> void:
	shelter_from_beam()

func turn_lens() -> void:
	lens_turned = true
	lens_rotated = true
	lens_aligned = true
	way_open = true
	boss_door_open = true
	open_way = true

func rotate_lens() -> void:
	turn_lens()

func align_lens() -> void:
	turn_lens()
