extends Node3D
## Stone Rest: a salvage camp in the Fallen City.

const VILLAGE_NAME: String = "Stone Rest"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("stone_rest")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "stone_cutter_amin", "name": "Stone Cutter Amin", "role": "Stone Cutter", "dlg": "start"},
		{"id": "coin_finder_lila", "name": "Coin Finder Lila", "role": "Coin Finder", "dlg": "start"},
		{"id": "rope_keeper_sabbir", "name": "Rope Keeper Sabbir", "role": "Rope Keeper", "dlg": "start"},
		{"id": "map_girl_rumi", "name": "Map Girl Rumi", "role": "Map Girl", "dlg": "start"},
		{"id": "elder_hamid", "name": "Elder Hamid", "role": "Elder", "dlg": "start"},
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
	var fountain := MeshInstance3D.new()
	fountain.name = "DryFountain"
	var fmesh := CylinderMesh.new()
	fmesh.height = 1.0
	fmesh.top_radius = 1.0
	fmesh.bottom_radius = 1.2
	fountain.mesh = fmesh
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.5, 0.5, 0.5)
	fmat.roughness = 0.9
	fountain.material_override = fmat
	fountain.position = Vector3(0.0, 0.5, 0.0)
	group.add_child(fountain)
	var arch := MeshInstance3D.new()
	arch.name = "BrokenArch"
	var amesh := BoxMesh.new()
	amesh.size = Vector3(2.0, 2.5, 0.4)
	arch.mesh = amesh
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color(0.45, 0.45, 0.48)
	amat.roughness = 0.9
	arch.material_override = amat
	arch.position = Vector3(6.0, 1.25, 2.0)
	group.add_child(arch)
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
