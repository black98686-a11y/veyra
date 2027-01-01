extends "res://scripts/dungeons/dungeon_root.gd"
## The Spire Beacon Puzzle: light the four corner beacons to unlock the crown.

var beacons_lit: int = 0
var puzzle_solved: bool = false

func _ready() -> void:
	boss_scene = "res://scenes/bosses/spire_crown_warden.tscn"
	dungeon_name = "Spire Beacon Puzzle"
	rooms = ["Entrance", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	dungeon_objective = "Light the beacons to unlock the crown."
	super._ready()

func light_beacon() -> void:
	beacons_lit += 1
	if beacons_lit >= 4:
		solve_puzzle()

func solve_puzzle() -> void:
	puzzle_solved = true
