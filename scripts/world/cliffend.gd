extends Node3D
## Cliffend: stone houses under the rock at the foot of the cliffs.

const VILLAGE_NAME: String = "Cliffend"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("cliffend")
	_build_npcs()
	_build_landmarks()
	_build_buildings()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "rope_maker", "name": "Rope Maker", "role": "Rope Maker", "dlg": "start"},
		{"id": "cliff_guide", "name": "Cliff Guide", "role": "Cliff Guide", "dlg": "start"},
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
	var lift := MeshInstance3D.new()
	lift.name = "RopeLift"
	var lmesh := BoxMesh.new()
	lmesh.size = Vector3(1.2, 3.0, 1.2)
	lift.mesh = lmesh
	var lmat := StandardMaterial3D.new()
	lmat.albedo_color = Color(0.5, 0.5, 0.55)
	lift.material_override = lmat
	lift.position = Vector3(0.0, 1.5, 0.0)
	group.add_child(lift)
	add_child(group)

func _build_buildings() -> void:
	if get_node_or_null("Buildings") != null:
		return
	var group := Node3D.new()
	group.name = "Buildings"
	for i in 9:
		var h := MeshInstance3D.new()
		h.name = "StoneHouse%d" % (i + 1)
		var hmesh := BoxMesh.new()
		hmesh.size = Vector3(2.4, 1.8, 2.6)
		h.mesh = hmesh
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = Color(0.5, 0.5, 0.5)
		h.material_override = hmat
		h.position = Vector3((i % 3) * 3.5, 0.9, (i / 3) * 3.5)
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
