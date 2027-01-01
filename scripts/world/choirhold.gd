extends Node3D
## Choirhold: a pale stone settlement among wind-carved arches.

const VILLAGE_NAME: String = "Choirhold"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("choirhold")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "choirmaster_vale", "name": "Choirmaster Vale", "role": "Choirmaster", "dlg": "start"},
		{"id": "stonecutter_ruth", "name": "Stonecutter Ruth", "role": "Stonecutter", "dlg": "start"},
		{"id": "bellows_boy_pip", "name": "Bellows Boy Pip", "role": "Bellows Boy", "dlg": "start"},
		{"id": "herder_anse", "name": "Herder Anse", "role": "Herder", "dlg": "start"},
		{"id": "keeper_lune", "name": "Keeper of Arches Lune", "role": "Keeper of Arches", "dlg": "start"},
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
	# A broken arch ring.
	var arch := MeshInstance3D.new()
	arch.name = "BrokenArchRing"
	var box := BoxMesh.new()
	box.size = Vector3(6.0, 0.4, 6.0)
	arch.mesh = box
	var amat := StandardMaterial3D.new()
	amat.albedo_color = Color(0.75, 0.72, 0.66)
	amat.roughness = 0.85
	arch.material_override = amat
	arch.position = Vector3(10.0, 0.2, 0.0)
	group.add_child(arch)
	# A wind well.
	var well := MeshInstance3D.new()
	well.name = "WindWell"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.2
	cyl.bottom_radius = 1.4
	cyl.height = 1.5
	well.mesh = cyl
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.6, 0.58, 0.52)
	wmat.roughness = 0.9
	well.material_override = wmat
	well.position = Vector3(-8.0, 0.75, 6.0)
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
