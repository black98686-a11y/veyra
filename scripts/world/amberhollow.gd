extends Node3D
## Amberhollow: a low, wind-bent settlement of mud-brick houses.

const VILLAGE_NAME: String = "Amberhollow"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("amberhollow")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "warden_amber", "name": "Warden Amber", "role": "Village Warden", "dlg": "start"},
		{"id": "smith_dust", "name": "Smith Dust", "role": "Shop Keeper", "dlg": "start"},
		{"id": "herbalist_grass", "name": "Herbalist Grass", "role": "Herbalist", "dlg": "start"},
		{"id": "farmer_reed", "name": "Farmer Reed", "role": "Farmer", "dlg": "start"},
		{"id": "elder_reach", "name": "Elder Reach", "role": "Elder", "dlg": "start"},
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
	# A water tank on stilts.
	var tank := MeshInstance3D.new()
	tank.name = "WaterTank"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.0
	cyl.bottom_radius = 1.0
	cyl.height = 2.0
	tank.mesh = cyl
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.6, 0.45, 0.2)
	tmat.roughness = 0.7
	tank.material_override = tmat
	tank.position = Vector3(10.0, 1.0, 0.0)
	group.add_child(tank)
	# A fire-watch tower.
	var tower := MeshInstance3D.new()
	tower.name = "FireWatchTower"
	var box := BoxMesh.new()
	box.size = Vector3(1.2, 5.0, 1.2)
	tower.mesh = box
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.4, 0.28, 0.12)
	wmat.roughness = 0.8
	tower.material_override = wmat
	tower.position = Vector3(-8.0, 2.5, 6.0)
	group.add_child(tower)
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