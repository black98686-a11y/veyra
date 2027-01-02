extends "res://scripts/dungeons/dungeon_root.gd"
## Fen Vault dungeon: sunken reed shrine under the fen.

func _ready() -> void:
	dungeon_name = "Fen Vault"
	boss_scene = "res://scenes/bosses/fen_mother_shirin.tscn"
	rooms = ["Entrance", "ReedShrine", "GlassFloor", "BellRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat Fen Mother Shirin"

	super._ready()
