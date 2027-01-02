extends Node3D
## Pierlight: a village on a long wooden pier over the fens.

const VILLAGE_NAME: String = "Pierlight"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("pierlight")
	_build_npcs()
	_build_landmarks()
	_build_buildings()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "lamp_keeper", "name": "Lamp Keeper", "role": "Lamp Keeper", "dlg": "start"},
		{"id": "boat_child", "name": "Boat Child", "role": "Boat Child", "dlg": "start"},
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
	tower.name = "LanternTower"
	var tmesh := BoxMesh.new()
	tmesh.size = Vector3(1.6, 5.0, 1.6)
	tower.mesh = tmesh
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.9, 0.8, 0.3)
	tower.material_override = tmat
	tower.position = Vector3(0.0, 2.5, 0.0)
	group.add_child(tower)
	add_child(group)

func _build_buildings() -> void:
	if get_node_or_null("Buildings") != null:
		return
	var group := Node3D.new()
	group.name = "Buildings"
	for i in 20:
		var h := MeshInstance3D.new()
		h.name = "PierHouse%d" % (i + 1)
		var hmesh := BoxMesh.new()
		hmesh.size = Vector3(1.6, 1.4, 2.0)
		h.mesh = hmesh
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = Color(0.6, 0.45, 0.3)
		h.material_override = hmat
		h.position = Vector3((i % 5) * 2.0, 0.7, (i / 5) * 2.0)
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
