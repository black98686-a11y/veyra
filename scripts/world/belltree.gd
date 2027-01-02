extends Node3D
## Belltree: sheds and a big rust bell in the iron orchard.

const VILLAGE_NAME: String = "Belltree"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("belltree")
	_build_npcs()
	_build_landmarks()
	_build_buildings()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "fruit_picker", "name": "Fruit Picker", "role": "Fruit Picker", "dlg": "start"},
		{"id": "wall_mason", "name": "Wall Mason", "role": "Wall Mason", "dlg": "start"},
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
	var bell := MeshInstance3D.new()
	bell.name = "BigRustBell"
	var bmesh := CylinderMesh.new()
	bmesh.top_radius = 0.6
	bmesh.bottom_radius = 0.8
	bmesh.height = 1.2
	bell.mesh = bmesh
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.6, 0.35, 0.2)
	bell.material_override = bmat
	bell.position = Vector3(0.0, 0.6, 0.0)
	group.add_child(bell)
	add_child(group)

func _build_buildings() -> void:
	if get_node_or_null("Buildings") != null:
		return
	var group := Node3D.new()
	group.name = "Buildings"
	for i in 14:
		var h := MeshInstance3D.new()
		h.name = "IronShed%d" % (i + 1)
		var hmesh := BoxMesh.new()
		hmesh.size = Vector3(2.0, 1.4, 2.4)
		h.mesh = hmesh
		var hmat := StandardMaterial3D.new()
		hmat.albedo_color = Color(0.5, 0.3, 0.25)
		h.material_override = hmat
		h.position = Vector3((i % 4) * 2.6, 0.7, (i / 4) * 2.6)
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
