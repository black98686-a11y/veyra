extends Node3D
## Sandwatch: a small settlement among the hot dunes.

const VILLAGE_NAME: String = "Sandwatch"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("sandwatch")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "dune_warden_sef", "name": "Dune Warden Sef", "role": "Dune Warden", "dlg": "start"},
		{"id": "water_seller_ila", "name": "Water Seller Ila", "role": "Water Seller", "dlg": "start"},
		{"id": "glassmaker_tor", "name": "Glassmaker Tor", "role": "Glassmaker", "dlg": "start"},
		{"id": "scout_nadi", "name": "Scout Nadi", "role": "Scout", "dlg": "start"},
		{"id": "elder_mira", "name": "Elder Mira", "role": "Elder", "dlg": "start"},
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
	var well := MeshInstance3D.new()
	well.name = "DryWell"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.2
	cyl.bottom_radius = 1.4
	cyl.height = 1.5
	well.mesh = cyl
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.7, 0.55, 0.35)
	wmat.roughness = 0.9
	well.material_override = wmat
	well.position = Vector3(0.0, 0.75, 0.0)
	group.add_child(well)
	var tower := MeshInstance3D.new()
	tower.name = "BrokenSandTower"
	var box := BoxMesh.new()
	box.size = Vector3(2.0, 4.0, 2.0)
	tower.mesh = box
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.6, 0.4, 0.25)
	tmat.roughness = 0.85
	tower.material_override = tmat
	tower.position = Vector3(8.0, 2.0, 4.0)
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
