extends Node3D
## Reedwater: a stilted settlement among the grey reeds of the Whisper Marsh.

const VILLAGE_NAME: String = "Reedwater"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("reedwater")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "reed_cutter_bel", "name": "Reed Cutter Bel", "role": "Reed Cutter", "dlg": "start"},
		{"id": "mist_reader_ovi", "name": "Mist Reader Ovi", "role": "Mist Reader", "dlg": "start"},
		{"id": "boatman_ruz", "name": "Boatman Ruz", "role": "Boatman", "dlg": "start"},
		{"id": "herbalist_shumi", "name": "Herbalist Shumi", "role": "Herbalist", "dlg": "start"},
		{"id": "elder_kalo", "name": "Elder Kalo", "role": "Elder", "dlg": "start"},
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
	var hut := MeshInstance3D.new()
	hut.name = "StiltedWatchHut"
	var hbox := BoxMesh.new()
	hbox.size = Vector3(2.0, 2.5, 2.0)
	hut.mesh = hbox
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.45, 0.4, 0.3)
	hmat.roughness = 0.85
	hut.material_override = hmat
	hut.position = Vector3(0.0, 1.25, 0.0)
	group.add_child(hut)
	var post := MeshInstance3D.new()
	post.name = "StoneFerryPost"
	var pcyl := CylinderMesh.new()
	pcyl.top_radius = 0.2
	pcyl.bottom_radius = 0.25
	pcyl.height = 3.0
	post.mesh = pcyl
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.5, 0.5, 0.45)
	pmat.roughness = 0.9
	post.material_override = pmat
	post.position = Vector3(8.0, 1.5, 4.0)
	group.add_child(post)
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