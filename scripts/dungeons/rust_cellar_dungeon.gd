extends "res://scripts/dungeons/dungeon_root.gd"
## The Rust Cellar dungeon: a deep store under the orchard rows.

func _ready() -> void:
	dungeon_name = "The Rust Cellar"
	boss_scene = "res://scenes/bosses/cellar_keeper_sohana.tscn"
	rooms = ["Entrance", "IronShelves", "RustCellar"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Cellar Keeper Sohana"

	super._ready()
