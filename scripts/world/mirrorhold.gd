extends Node3D
## Mirrorhold: the Starfall Rise village.

const VILLAGE_NAME: String = "Mirrorhold"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("mirrorhold")
	_build_npcs()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "warden_rise", "name": "Warden Star", "role": "Village Warden", "dlg": "start"},
		{"id": "smith_mirror", "name": "Smith Prism", "role": "Shop Keeper", "dlg": "start"},
		{"id": "lensmaker_rise", "name": "Lens-Maker Luma", "role": "Lens-Maker", "dlg": "start"},
		{"id": "herbalist_rise", "name": "Herbalist Glow", "role": "Herbalist", "dlg": "start"},
		{"id": "elder_rise", "name": "Elder Comet", "role": "Elder", "dlg": "start"},
	]
	for i in sets.size():
		var info = sets[i]
		var npc := CharacterBody3D.new()
		npc.name = String(info["name"]).replace(" ", "").replace("-", "")
		npc.set_script(load("res://scripts/npcs/npc.gd"))
		npc.set("npc_id", info["id"])
		npc.set("npc_name", info["name"])
		npc.set("role", info["role"])
		npc.set("dialogue_start", info["dlg"])
		npc.position = Vector3(i * 2.0, 0.0, 0.0)
		add_child(npc)
		npcs.append(npc)

func _build_fast_travel_point() -> void:
	var ftp := Node3D.new()
	ftp.name = "FastTravelPoint"
	ftp.add_to_group("fast_travel_points")
	ftp.set_meta("unlocked", false)
	add_child(ftp)

func unlock_fast_travel() -> void:
	for c in get_children():
		if c.is_in_group("fast_travel_points"):
			c.set_meta("unlocked", true)

func enter() -> void:
	unlock_fast_travel()
