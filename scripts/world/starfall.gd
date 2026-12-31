extends Node3D
## Starfall: the Hollow Observatory village.

const VILLAGE_NAME: String = "Starfall"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("starfall")
	_build_npcs()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "warden_observatory", "name": "Warden Star", "role": "Village Warden", "dlg": "start"},
		{"id": "smith_observatory", "name": "Smith Mirror", "role": "Shop Keeper", "dlg": "start"},
		{"id": "herbalist_observatory", "name": "Herbalist Nebula", "role": "Herbalist", "dlg": "start"},
		{"id": "starreader_observatory", "name": "Star-Reader", "role": "Star-Reader", "dlg": "start"},
		{"id": "elder_observatory", "name": "Elder Observatory", "role": "Elder", "dlg": "start"},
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
