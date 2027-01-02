extends Node3D
## Caravanstop: a small camp in the glass desert.

const VILLAGE_NAME: String = "Caravanstop"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("caravanstop")
	_build_npcs()
	_build_landmarks()
	_build_buildings()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "water_seller", "name": "Water Seller", "role": "Water Seller", "dlg": "start"},
		{"id": "guide", "name": "Guide", "role": "Guide", "dlg": "start"},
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
	well.name = "Well"
	var wmesh := CylinderMesh.new()
	wmesh.height = 1.0
	wmesh.top_radius = 0.8
	wmesh.bottom_radius = 0.8
	well.mesh = wmesh
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.7, 0.7, 0.75)
	well.material_override = wmat
	well.position = Vector3(0.0, 0.5, 0.0)
	group.add_child(well)
	add_child(group)

func _build_buildings() -> void:
	if get_node_or_null("Buildings") != null:
		return
	var group := Node3D.new()
	group.name = "Buildings"
	for i in 10:
		var t := MeshInstance3D.new()
		t.name = "Tent%d" % (i + 1)
		var tmesh := BoxMesh.new()
		tmesh.size = Vector3(2.0, 1.5, 2.0)
		t.mesh = tmesh
		var tmat := StandardMaterial3D.new()
		tmat.albedo_color = Color(0.9, 0.85, 0.7)
		t.material_override = tmat
		t.position = Vector3((i % 5) * 3.0, 0.75, (i / 5) * 3.0)
		group.add_child(t)
	for i in 2:
		var h := MeshInstance3D.new()
		h.name = "StoneHut%d" % (i + 1)
		var hmesh := BoxMesh.new()
		hmesh.size = Vector3(2.5, 2.0, 2.5)
		h.mesh = hmesh
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = Color(0.6, 0.6, 0.65)
		h.material_override = hmat
		h.position = Vector3(20.0 + i * 4.0, 1.0, 0.0)
		group.add_child(h)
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
