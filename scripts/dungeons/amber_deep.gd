extends "res://scripts/dungeons/dungeon_root.gd"
## Amber deep dungeon: resin gully, dust vault, resin warden.

func _ready() -> void:
	dungeon_name = "Amber Deep"
	boss_scene = "res://scenes/bosses/amber_deep_boss.tscn"
	rooms = ["Entrance", "GullyWalk", "ResinVault", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)
	enemy_scenes = ["res://scenes/enemies/crawler.tscn", "res://scenes/enemies/wisp.tscn"]
	dungeon_objective = "Defeat the Resin Warden"

	super._ready()
