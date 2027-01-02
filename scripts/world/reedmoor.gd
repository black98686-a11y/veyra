extends Node3D
## Reedmoor: a village of boat houses on the amber marsh.

const VILLAGE_NAME: String = "Reedmoor"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("reedmoor")
	_build_npcs()
	_build_landmarks()
	_build_buildings()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "net_mender", "name": "Net Mender", "role": "Net Mender", "dlg": "start"},
		{"id": "lamp_lighter", "name": "Lamp Lighter", "role": "Lamp Lighter", "dlg": "start"},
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
	var bridge := MeshInstance3D.new()
	bridge.name = "ReedBridge"
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(6.0, 0.3, 1.2)
	bridge.mesh = bmesh
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.6, 0.5, 0.25)
	bridge.material_override = bmat
	bridge.position = Vector3(0.0, 0.5, 0.0)
	group.add_child(bridge)
	add_child(group)

func _build_buildings() -> void:
	if get_node_or_null("Buildings") != null:
		return
	var group := Node3D.new()
	group.name = "Buildings"
	for i in 9:
		var h := MeshInstance3D.new()
		h.name = "BoatHouse%d" % (i + 1)
		var hmesh := BoxMesh.new()
		hmesh.size = Vector3(2.4, 1.6, 3.0)
		h.mesh = hmesh
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = Color(0.55, 0.4, 0.25)
		h.material_override = hmat
		h.position = Vector3((i % 3) * 3.5, 0.8, (i / 3) * 3.5)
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
