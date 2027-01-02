extends Node3D
## Reedhold: a stilt village in the Glass Fen.

const VILLAGE_NAME: String = "Reedhold"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("reedhold")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "reed_cutter_moti", "name": "Reed Cutter Moti", "role": "Reed Cutter", "dlg": "start"},
		{"id": "boat_girl_shirin", "name": "Boat Girl Shirin", "role": "Boat Girl", "dlg": "start"},
		{"id": "net_mender_anwar", "name": "Net Mender Anwar", "role": "Net Mender", "dlg": "start"},
		{"id": "frog_singer_tutul", "name": "Frog Singer Tutul", "role": "Frog Singer", "dlg": "start"},
		{"id": "elder_shamsu", "name": "Elder Shamsu", "role": "Elder", "dlg": "start"},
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
	var tower := MeshInstance3D.new()
	tower.name = "WatchTower"
	var tmesh := CylinderMesh.new()
	tmesh.height = 4.0
	tmesh.top_radius = 0.4
	tmesh.bottom_radius = 0.6
	tower.mesh = tmesh
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.4, 0.35, 0.3)
	tmat.roughness = 0.8
	tower.material_override = tmat
	tower.position = Vector3(0.0, 2.0, 0.0)
	group.add_child(tower)
	var bridge := MeshInstance3D.new()
	bridge.name = "ReedBridge"
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(3.0, 0.3, 1.0)
	bridge.mesh = bmesh
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.35, 0.5, 0.3)
	bmat.roughness = 0.9
	bridge.material_override = bmat
	bridge.position = Vector3(6.0, 0.8, 2.0)
	group.add_child(bridge)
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
