extends Node3D
## Venthollow: a stone town built over the vents.

const VILLAGE_NAME: String = "Venthollow"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("venthollow")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "steam_guide_selim", "name": "Steam Guide Selim", "role": "Steam Guide", "dlg": "start"},
		{"id": "pool_watcher_rina", "name": "Pool Watcher Rina", "role": "Pool Watcher", "dlg": "start"},
		{"id": "egg_boiler_jalal", "name": "Egg Boiler Jalal", "role": "Egg Boiler", "dlg": "start"},
		{"id": "mud_girl_sumi", "name": "Mud Girl Sumi", "role": "Mud Girl", "dlg": "start"},
		{"id": "elder_faruk", "name": "Elder Faruk", "role": "Elder", "dlg": "start"},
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
	var col := MeshInstance3D.new()
	col.name = "SteamColumn"
	var cmesh := CylinderMesh.new()
	cmesh.height = 4.0
	cmesh.top_radius = 0.6
	cmesh.bottom_radius = 0.9
	col.mesh = cmesh
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.9, 0.9, 0.95)
	cmat.roughness = 0.4
	col.material_override = cmat
	col.position = Vector3(0.0, 2.0, 0.0)
	group.add_child(col)
	var bath := MeshInstance3D.new()
	bath.name = "StoneBath"
	var bmesh := BoxMesh.new()
	bmesh.size = Vector3(3.0, 0.6, 2.0)
	bath.mesh = bmesh
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.6, 0.6, 0.65)
	bmat.roughness = 0.7
	bath.material_override = bmat
	bath.position = Vector3(6.0, 0.3, 2.0)
	group.add_child(bath)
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
