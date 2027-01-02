extends Node3D
## Tidemark: a reef settlement on the Hollow Reef.

const VILLAGE_NAME: String = "Tidemark"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("tidemark")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "reef_walker_anu", "name": "Reef Walker Anu", "role": "Reef Walker", "dlg": "start"},
		{"id": "tide_reader_imran", "name": "Tide Reader Imran", "role": "Tide Reader", "dlg": "start"},
		{"id": "net_mender_shila", "name": "Net Mender Shila", "role": "Net Mender", "dlg": "start"},
		{"id": "shell_picker_joya", "name": "Shell Picker Joya", "role": "Shell Picker", "dlg": "start"},
		{"id": "elder_bashir", "name": "Elder Bashir", "role": "Elder", "dlg": "start"},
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
	var arch := MeshInstance3D.new()
	arch.name = "CoralArch"
	var abox := BoxMesh.new()
	abox.size = Vector3(3.0, 2.5, 1.0)
	arch.mesh = abox
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color(0.9, 0.5, 0.4)
	amat.roughness = 0.7
	arch.material_override = amat
	arch.position = Vector3(0.0, 1.25, 0.0)
	group.add_child(arch)
	var bell := MeshInstance3D.new()
	bell.name = "TideBellPost"
	var bbox := BoxMesh.new()
	bbox.size = Vector3(0.3, 2.0, 0.3)
	bell.mesh = bbox
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.6, 0.6, 0.5)
	bmat.roughness = 0.6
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
