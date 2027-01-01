extends Node3D
## Lowfen: a damp settlement of mossy stone and reed roofs on the moor.

const VILLAGE_NAME: String = "Lowfen"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("lowfen")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "moss_reeve", "name": "Moss Reeve", "role": "Village Head", "dlg": "start"},
		{"id": "netter_sable", "name": "Netter Sable", "role": "Fisher", "dlg": "start"},
		{"id": "bell_keeper_odo", "name": "Bell Keeper Odo", "role": "Bell Keeper", "dlg": "start"},
		{"id": "herb_girl_nine", "name": "Herb Girl Nine", "role": "Herbalist", "dlg": "start"},
		{"id": "ferrier_tam", "name": "Ferrier Tam", "role": "Farrier", "dlg": "start"},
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
	# A leaning bell tower.
	var tower := MeshInstance3D.new()
	tower.name = "LeaningBellTower"
	var box := BoxMesh.new()
	box.size = Vector3(1.2, 5.0, 1.2)
	tower.mesh = box
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.35, 0.32, 0.28)
	tmat.roughness = 0.8
	tower.material_override = tmat
	tower.position = Vector3(10.0, 2.5, 0.0)
	tower.rotation_degrees = Vector3(0.0, 0.0, 8.0)
	group.add_child(tower)
	# A sunken causeway.
	var causeway := MeshInstance3D.new()
	causeway.name = "SunkenCauseway"
	var cbox := BoxMesh.new()
	cbox.size = Vector3(6.0, 0.3, 2.0)
	causeway.mesh = cbox
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.25, 0.28, 0.22)
	cmat.roughness = 0.9
	causeway.material_override = cmat
	causeway.position = Vector3(-8.0, 0.15, 6.0)
	group.add_child(causeway)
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
