extends Node3D
## Emberwell: a terraced garden settlement on the Ash Garden.

const VILLAGE_NAME: String = "Emberwell"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("emberwell")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "bed_tender_osun", "name": "Bed Tender Osun", "role": "Bed Tender", "dlg": "start"},
		{"id": "ash_gardener_lila", "name": "Ash Gardener Lila", "role": "Ash Gardener", "dlg": "start"},
		{"id": "seed_keeper_fatima", "name": "Seed Keeper Fatima", "role": "Seed Keeper", "dlg": "start"},
		{"id": "water_carrier_reza", "name": "Water Carrier Reza", "role": "Water Carrier", "dlg": "start"},
		{"id": "elder_tanvir", "name": "Elder Tanvir", "role": "Elder", "dlg": "start"},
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
	var trough := MeshInstance3D.new()
	trough.name = "StoneWateringTrough"
	var tbox := BoxMesh.new()
	tbox.size = Vector3(2.0, 0.8, 1.0)
	trough.mesh = tbox
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = Color(0.5, 0.5, 0.45)
	tmat.roughness = 0.9
	trough.material_override = tmat
	trough.position = Vector3(0.0, 0.4, 0.0)
	group.add_child(trough)
	var shrine := MeshInstance3D.new()
	shrine.name = "SmokeVentShrine"
	var sbox := BoxMesh.new()
	sbox.size = Vector3(1.5, 2.0, 1.5)
	shrine.mesh = sbox
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.35, 0.3, 0.25)
	smat.roughness = 0.85
	shrine.material_override = smat
	shrine.position = Vector3(8.0, 1.0, 4.0)
	group.add_child(shrine)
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
