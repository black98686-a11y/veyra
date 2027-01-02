extends Node3D
## Coppergate: a hill town on three terraces.

const VILLAGE_NAME: String = "Coppergate"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("coppergate")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "stair_guide_kamrul", "name": "Stair Guide Kamrul", "role": "Stair Guide", "dlg": "start"},
		{"id": "copper_smith_rehana", "name": "Copper Smith Rehana", "role": "Copper Smith", "dlg": "start"},
		{"id": "water_carrier_aziz", "name": "Water Carrier Aziz", "role": "Water Carrier", "dlg": "start"},
		{"id": "goat_girl_taslima", "name": "Goat Girl Taslima", "role": "Goat Girl", "dlg": "start"},
		{"id": "elder_jabbar", "name": "Elder Jabbar", "role": "Elder", "dlg": "start"},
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
	var stair := MeshInstance3D.new()
	stair.name = "CopperStair"
	var smesh := BoxMesh.new()
	smesh.size = Vector3(2.0, 0.3, 1.0)
	stair.mesh = smesh
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.7, 0.45, 0.2)
	smat.roughness = 0.6
	stair.material_override = smat
	stair.position = Vector3(0.0, 0.15, 0.0)
	group.add_child(stair)
	var well := MeshInstance3D.new()
	well.name = "DryStepWell"
	var wmesh := CylinderMesh.new()
	wmesh.height = 1.5
	wmesh.top_radius = 0.8
	wmesh.bottom_radius = 1.0
	well.mesh = wmesh
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.5, 0.35, 0.25)
	wmat.roughness = 0.9
	well.material_override = wmat
	well.position = Vector3(6.0, 0.75, 2.0)
	group.add_child(well)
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
