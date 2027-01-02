extends Node3D
## Trenchhold: a camp in the drowned trench.

const VILLAGE_NAME: String = "Trenchhold"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("trenchhold")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "trench_guide_kael", "name": "Trench Guide Kael", "role": "Trench Guide", "dlg": "start"},
		{"id": "jelly_keeper_noor", "name": "Jelly Keeper Noor", "role": "Jelly Keeper", "dlg": "start"},
		{"id": "innkeeper_hira", "name": "Innkeeper Hira", "role": "Innkeeper", "dlg": "start"},
		{"id": "shopkeeper_bari", "name": "Shopkeeper Bari", "role": "Shopkeeper", "dlg": "start"},
		{"id": "elder_dina", "name": "Elder Dina", "role": "Elder", "dlg": "start"},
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
	var inn := MeshInstance3D.new()
	inn.name = "DrownedInn"
	var imesh := BoxMesh.new()
	imesh.size = Vector3(3.0, 1.5, 2.0)
	inn.mesh = imesh
	var imat := StandardMaterial3D.new()
	imat.albedo_color = Color(0.3, 0.4, 0.6)
	inn.material_override = imat
	inn.position = Vector3(0.0, 1.0, 0.0)
	group.add_child(inn)
	var shop := MeshInstance3D.new()
	shop.name = "CoralShop"
	var smesh := BoxMesh.new()
	smesh.size = Vector3(2.5, 1.2, 1.5)
	shop.mesh = smesh
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.5, 0.3, 0.5)
	shop.material_override = smat
	shop.position = Vector3(6.0, 0.8, 2.0)
	group.add_child(shop)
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
