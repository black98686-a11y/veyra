extends "res://scripts/dungeons/dungeon_root.gd"
## The Orchard Vault: four rooms, a falling lantern-fruit hazard, lanternfruit loot.

var falling_fruit_hazard: bool = true
var fruit_fall_timer: float = 0.0
var fruits_fallen: int = 0
var safe_cover_used: bool = false
var cover_reached: bool = false

func _ready() -> void:
	boss_scene = "res://scenes/bosses/orchard_keeper.tscn"
	super._ready()
	dungeon_name = "The Orchard Vault"
	rooms = ["Entrance", "PressRoom", "FruitHall", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)

func trigger_fruit_fall() -> void:
	falling_fruit_hazard = true

func stop_fruit_fall() -> void:
	falling_fruit_hazard = false

func fall_fruit() -> void:
	fruits_fallen += 1

func shelter_under_roots() -> void:
	safe_cover_used = true
	cover_reached = true
	falling_fruit_hazard = false
