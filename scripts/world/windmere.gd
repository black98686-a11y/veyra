extends Node3D
## Windmere: a camp on the saffron steppe.

const VILLAGE_NAME: String = "Windmere"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("windmere")
	_build_npcs()
	_build_landmarks()
	_build_buildings()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "miller_aldric", "name": "Miller Aldric", "role": "Miller", "dlg": "start"},
		{"id": "road_guard_sera", "name": "Road Guard Sera", "role": "Road Guard", "dlg": "start"},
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
	var windmill := MeshInstance3D.new()
	windmill.name = "Windmill"
	var wmesh := CylinderMesh.new()
	wmesh.height = 4.0
	wmesh.top_radius = 0.2
	wmesh.bottom_radius = 0.6
	windmill.mesh = wmesh
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.85, 0.75, 0.4)
	windmill.material_override = wmat
	windmill.position = Vector3(0.0, 2.0, 0.0)
	group.add_child(windmill)
	var well := MeshInstance3D.new()
	well.name = "DryWell"
	var wemesh := CylinderMesh.new()
	wemesh.height = 1.0
	wemesh.top_radius = 0.8
	wemesh.bottom_radius = 0.8
	well.mesh = wemesh
	var wemat := StandardMaterial3D.new()
	wemat.albedo_color = Color(0.5, 0.4, 0.3)
	well.material_override = wemat
	well.position = Vector3(8.0, 0.5, 2.0)
	group.add_child(well)
	add_child(group)

func _build_buildings() -> void:
	if get_node_or_null("Buildings") != null:
		return
	var group := Node3D.new()
	group.name = "Buildings"
	for i in 11:
		var b := MeshInstance3D.new()
		b.name = "Building%d" % (i + 1)
		var bmesh := BoxMesh.new()
		bmesh.size = Vector3(2.0, 1.5, 2.0)
		b.mesh = bmesh
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(0.7, 0.6, 0.35)
		b.material_override = bmat
		b.position = Vector3((i % 4) * 4.0, 0.75, (i / 4) * 4.0)
		group.add_child(b)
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
