extends "res://scripts/dungeons/dungeon_root.gd"
## Spire beacon puzzle dungeon: four corner beacons, crown unlocks when all lit.

var beacons_lit: int = 0
var puzzle_solved: bool = false

func _ready() -> void:
	boss_scene = "res://scenes/bosses/spire_crown_warden.tscn"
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
