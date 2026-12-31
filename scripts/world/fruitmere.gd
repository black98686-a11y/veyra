extends Node3D
## Fruitmere: the Lantern Orchard village.

const VILLAGE_NAME: String = "Fruitmere"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("fruitmere")
	_build_npcs()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "warden_orchard", "name": "Warden Bramble", "role": "Village Warden", "dlg": "start"},
		{"id": "smith_orchard", "name": "Smith Cider", "role": "Shop Keeper", "dlg": "start"},
		{"id": "herbalist_orchard", "name": "Herbalist Blossom", "role": "Herbalist", "dlg": "start"},
		{"id": "forager_orchard", "name": "Forager Pip", "role": "Forager", "dlg": "start"},
		{"id": "elder_orchard", "name": "Elder Root", "role": "Elder", "dlg": "start"},
	]
	for i in sets.size():
		var info = sets[i]
		var npc := CharacterBody3D.new()
		npc.name = String(info["name"]).replace(" ", "")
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
