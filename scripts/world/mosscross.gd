extends Node3D
## Mosscross: a village in the Jade Thicket.

const VILLAGE_NAME: String = "Mosscross"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("mosscross")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "bamboo_cutter_rana", "name": "Bamboo Cutter Rana", "role": "Bamboo Cutter", "dlg": "start"},
		{"id": "frog_catcher_sita", "name": "Frog Catcher Sita", "role": "Frog Catcher", "dlg": "start"},
		{"id": "path_guide_oli", "name": "Path Guide Oli", "role": "Path Guide", "dlg": "start"},
		{"id": "tea_maker_habib", "name": "Tea Maker Habib", "role": "Tea Maker", "dlg": "start"},
		{"id": "elder_nahar", "name": "Elder Nahar", "role": "Elder", "dlg": "start"},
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

func _build_landmarks() -> void:
	if get_node_or_null("Landmarks") != null:
		return
	var group := Node3D.new()
	group.name = "Landmarks"
	var bamboo := MeshInstance3D.new()
	bamboo.name = "GiantBamboo"
	var bmesh := CylinderMesh.new()
	bmesh.height = 4.0
	bmesh.top_radius = 0.3
	bmesh.bottom_radius = 0.5
	bamboo.mesh = bmesh
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.3, 0.6, 0.35)
	bmat.roughness = 0.7
	bamboo.material_override = bmat
	bamboo.position = Vector3(0.0, 2.0, 0.0)
	group.add_child(bamboo)
	var bridge := MeshInstance3D.new()
	bridge.name = "MoonBridge"
	var brmesh := BoxMesh.new()
	brmesh.size = Vector3(3.0, 0.3, 1.0)
	bridge.mesh = brmesh
	var brmat := StandardMaterial3D.new()
	brmat.albedo_color = Color(0.6, 0.5, 0.35)
	brmat.roughness = 0.8
	bridge.material_override = brmat
	bridge.position = Vector3(6.0, 0.8, 2.0)
	group.add_child(bridge)
	add_child(group)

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
