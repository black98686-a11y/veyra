extends Node3D
## Brinewatch: the Saltwind Terraces village.

const VILLAGE_NAME: String = "Brinewatch"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("brinewatch")
	_build_npcs()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "warden_terrace", "name": "Warden Brine", "role": "Village Warden", "dlg": "start"},
		{"id": "smith_terrace", "name": "Smith Flux", "role": "Shop Keeper", "dlg": "start"},
		{"id": "herbalist_terrace", "name": "Herbalist Sage", "role": "Herbalist", "dlg": "start"},
		{"id": "windreader_terrace", "name": "Wind-Reader Oona", "role": "Wind-Reader", "dlg": "start"},
		{"id": "elder_terrace", "name": "Elder Crag", "role": "Elder", "dlg": "start"},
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
