extends Node3D
## Snowgate: a village in the White Scarp.

const VILLAGE_NAME: String = "Snowgate"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("snowgate")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "ice_guide_toma", "name": "Ice Guide Toma", "role": "Ice Guide", "dlg": "start"},
		{"id": "rope_maker_nusrat", "name": "Rope Maker Nusrat", "role": "Rope Maker", "dlg": "start"},
		{"id": "snow_reader_vik", "name": "Snow Reader Vik", "role": "Snow Reader", "dlg": "start"},
		{"id": "fur_trader_alta", "name": "Fur Trader Alta", "role": "Fur Trader", "dlg": "start"},
		{"id": "elder_rahim", "name": "Elder Rahim", "role": "Elder", "dlg": "start"},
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
	var fall := MeshInstance3D.new()
	fall.name = "FrozenFall"
	var fmesh := BoxMesh.new()
	fmesh.size = Vector3(1.0, 4.0, 0.6)
	fall.mesh = fmesh
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.75, 0.85, 0.95)
	fmat.roughness = 0.3
	fall.material_override = fmat
	fall.position = Vector3(0.0, 2.0, 0.0)
	group.add_child(fall)
	var shelter := MeshInstance3D.new()
	shelter.name = "WindShelter"
	var smesh := BoxMesh.new()
	smesh.size = Vector3(2.0, 1.6, 1.6)
	shelter.mesh = smesh
	var smat := StandardMaterial3D.new()
	smat.albedo_color = Color(0.45, 0.4, 0.35)
	smat.roughness = 0.9
	shelter.material_override = smat
	shelter.position = Vector3(6.0, 0.8, 2.0)
	group.add_child(shelter)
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
