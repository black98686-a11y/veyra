extends "res://scripts/dungeons/dungeon_root.gd"
## The Icebound Vault: cracking-ice floors, falling-icicle hazard, cold loot.

var ice_cracked: bool = false
var icicle_fall_active: bool = true

func _ready() -> void:
	boss_scene = "res://scenes/bosses/hoarfrost_chorister.tscn"
	super._ready()
	dungeon_name = "Icebound Vault"
	rooms = ["Entrance", "IceChamber", "CrackingFloor", "BossRoom"]
	entrance_pos = Vector3(0, 0, 0)
	exit_pos = Vector3(0, 0, -2)

func crack_ice() -> void:
	ice_cracked = true

func trigger_icicles() -> void:
	icicle_fall_active = true
