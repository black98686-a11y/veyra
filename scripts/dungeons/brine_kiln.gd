extends "res://scripts/dungeons/dungeon_root.gd"
## The Brine Kiln: four rooms, a shifting gust tide hazard, saltglass loot.

var gust_tide_hazard: bool = true
var gust_timer: float = 0.0
var gust_strength: float = 0.0
var gusts_survived: int = 0
var sheltered: bool = false

func _ready() -> void:
	boss_scene = "res://scenes/bosses/saltwind_matron.tscn"
	dungeon_name = "The Brine Kiln"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Survive the gust tide and reach the boss."
	super._ready()

func trigger_gust_tide() -> void:
	gust_tide_hazard = true
	gust_strength = 1.0

func stop_gust_tide() -> void:
	gust_tide_hazard = false
	gust_strength = 0.0

func shift_gust(strength: float) -> void:
	gust_strength = clampf(strength, 0.0, 1.0)
	gusts_survived += 1

func shelter_from_gust() -> void:
	sheltered = true
	gust_tide_hazard = false
