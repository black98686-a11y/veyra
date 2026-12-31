extends "res://scripts/dungeons/dungeon.gd"
## The Spire Beacon Puzzle: light the four corner beacons to unlock the crown.

var beacons_lit: int = 0
var puzzle_solved: bool = false

func _ready() -> void:
	super._ready()
	dungeon_name = "Spire Beacon Puzzle"
	rooms = ["Entrance", "BeaconChamber", "CrownRoom", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)

func light_beacon() -> void:
	beacons_lit += 1
	if beacons_lit >= 4:
		solve_puzzle()

func solve_puzzle() -> void:
	puzzle_solved = true