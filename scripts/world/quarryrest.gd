extends Node3D
## Quarryrest: a camp at the frost quarry.

const VILLAGE_NAME: String = "Quarryrest"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("quarryrest")
	_build_npcs()
	_build_landmarks()
	_build_buildings()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "mason_torin", "name": "Mason Torin", "role": "Mason", "dlg": "start"},
		{"id": "night_watch_vera", "name": "Night Watch Vera", "role": "Night Watch", "dlg": "start"},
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
	var crane := MeshInstance3D.new()
	crane.name = "StoneCrane"
	var cmesh := BoxMesh.new()
	cmesh.size = Vector3(1.0, 4.0, 1.0)
	crane.mesh = cmesh
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.5, 0.5, 0.55)
	crane.material_override = cmat
	crane.position = Vector3(0.0, 2.0, 0.0)
	group.add_child(crane)
	var face := MeshInstance3D.new()
	face.name = "QuarryFace"
	var fmesh := BoxMesh.new()
	fmesh.size = Vector3(6.0, 3.0, 0.5)
	face.mesh = fmesh
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.4, 0.4, 0.45)
	face.material_override = fmat
	face.position = Vector3(6.0, 1.5, 2.0)
	group.add_child(face)
	add_child(group)

func _build_buildings() -> void:
	if get_node_or_null("Buildings") != null:
		return
	var group := Node3D.new()
	group.name = "Buildings"
	for i in 12:
		var b := MeshInstance3D.new()
		b.name = "Building%d" % (i + 1)
		var bmesh := BoxMesh.new()
		bmesh.size = Vector3(2.0, 1.5, 2.0)
		b.mesh = bmesh
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(0.6, 0.6, 0.65)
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
