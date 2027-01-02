extends Node3D
## Fallhollow: a village in the Russet Wood.

const VILLAGE_NAME: String = "Fallhollow"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("fallhollow")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "leaf_warden_otis", "name": "Leaf Warden Otis", "role": "Leaf Warden", "dlg": "start"},
		{"id": "sap_tapper_runa", "name": "Sap Tapper Runa", "role": "Sap Tapper", "dlg": "start"},
		{"id": "path_keeper_sela", "name": "Path Keeper Sela", "role": "Path Keeper", "dlg": "start"},
		{"id": "nut_gatherer_hamid", "name": "Nut Gatherer Hamid", "role": "Nut Gatherer", "dlg": "start"},
		{"id": "elder_yara", "name": "Elder Yara", "role": "Elder", "dlg": "start"},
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
	var oak := MeshInstance3D.new()
	oak.name = "HollowOak"
	var omesh := CylinderMesh.new()
	omesh.height = 3.0
	omesh.top_radius = 0.6
	omesh.bottom_radius = 0.8
	oak.mesh = omesh
	var omat := StandardMaterial3D.new()
	omat.albedo_color = Color(0.45, 0.28, 0.12)
	omat.roughness = 0.9
	oak.material_override = omat
	oak.position = Vector3(0.0, 1.5, 0.0)
	group.add_child(oak)
	var bell := MeshInstance3D.new()
	bell.name = "FogBell"
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(0.4, 0.6, 0.4)
	bell.mesh = bmesh
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.7, 0.7, 0.75)
	bmat.roughness = 0.5
	bell.material_override = bmat
	bell.position = Vector3(6.0, 1.0, 2.0)
	group.add_child(bell)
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
