extends Node3D
## Highwatch: a small watch village on the bone plateau.

const VILLAGE_NAME: String = "Highwatch"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("highwatch")
	_build_npcs()
	_build_landmarks()
	_build_buildings()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "lookout", "name": "Lookout", "role": "Lookout", "dlg": "start"},
		{"id": "stone_cutter", "name": "Stone Cutter", "role": "Stone Cutter", "dlg": "start"},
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
	var tower := MeshInstance3D.new()
	tower.name = "WatchTower"
	var tmesh := CylinderMesh.new()
	tmesh.height = 6.0
	tmesh.top_radius = 0.6
	tmesh.bottom_radius = 1.0
	tower.mesh = tmesh
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.85, 0.85, 0.8)
	tower.material_override = tmat
	tower.position = Vector3(0.0, 3.0, 0.0)
	group.add_child(tower)
	add_child(group)

func _build_buildings() -> void:
	if get_node_or_null("Buildings") != null:
		return
	var group := Node3D.new()
	group.name = "Buildings"
	for i in 9:
		var h := MeshInstance3D.new()
		h.name = "StoneHut%d" % (i + 1)
		var hmesh := BoxMesh.new()
		hmesh.size = Vector3(2.2, 1.8, 2.2)
		h.mesh = hmesh
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = Color(0.8, 0.8, 0.75)
		h.material_override = hmat
		h.position = Vector3((i % 3) * 3.0, 0.9, (i / 3) * 3.0)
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
