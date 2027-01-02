extends Node3D
## Saltmere: a village in the Salt Waste.

const VILLAGE_NAME: String = "Saltmere"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("saltmere")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "salt_digger_bashir", "name": "Salt Digger Bashir", "role": "Salt Digger", "dlg": "start"},
		{"id": "rope_walker_jui", "name": "Rope Walker Jui", "role": "Rope Walker", "dlg": "start"},
		{"id": "water_seller_farid", "name": "Water Seller Farid", "role": "Water Seller", "dlg": "start"},
		{"id": "child_guide_nina", "name": "Child Guide Nina", "role": "Child Guide", "dlg": "start"},
		{"id": "elder_kamal", "name": "Elder Kamal", "role": "Elder", "dlg": "start"},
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
	var well := MeshInstance3D.new()
	well.name = "DryWell"
	var wmesh := CylinderMesh.new()
	wmesh.height = 1.2
	wmesh.top_radius = 0.8
	wmesh.bottom_radius = 0.8
	well.mesh = wmesh
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.75, 0.7, 0.6)
	wmat.roughness = 0.9
	well.material_override = wmat
	well.position = Vector3(0.0, 0.6, 0.0)
	group.add_child(well)
	var ring := MeshInstance3D.new()
	ring.name = "SaltPillarRing"
	var rmesh := CylinderMesh.new()
	rmesh.height = 2.0
	rmesh.top_radius = 0.3
	rmesh.bottom_radius = 0.4
	ring.mesh = rmesh
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.9, 0.88, 0.8)
	rmat.roughness = 0.6
	ring.material_override = rmat
	ring.position = Vector3(6.0, 1.0, 2.0)
	group.add_child(ring)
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
