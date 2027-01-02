extends Node3D
## Sporefall: a camp under a huge cap mushroom.

const VILLAGE_NAME: String = "Sporefall"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("sporefall")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "cap_cutter_nayeem", "name": "Cap Cutter Nayeem", "role": "Cap Cutter", "dlg": "start"},
		{"id": "spore_reader_muna", "name": "Spore Reader Muna", "role": "Spore Reader", "dlg": "start"},
		{"id": "lantern_boy_rafi", "name": "Lantern Boy Rafi", "role": "Lantern Boy", "dlg": "start"},
		{"id": "moss_girl_keya", "name": "Moss Girl Keya", "role": "Moss Girl", "dlg": "start"},
		{"id": "elder_sultan", "name": "Elder Sultan", "role": "Elder", "dlg": "start"},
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
	var cap := MeshInstance3D.new()
	cap.name = "GiantCap"
	var cmesh := SphereMesh.new()
	cmesh.radius = 2.0
	cmesh.height = 3.0
	cap.mesh = cmesh
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.7, 0.5, 0.8)
	cmat.roughness = 0.5
	cap.material_override = cmat
	cap.position = Vector3(0.0, 2.0, 0.0)
	group.add_child(cap)
	var ring := MeshInstance3D.new()
	ring.name = "GlowingRing"
	var rmesh := TorusMesh.new()
	rmesh.inner_radius = 1.5
	rmesh.outer_radius = 2.0
	ring.mesh = rmesh
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(0.4, 0.8, 1.0)
	rmat.emission_enabled = true
	rmat.emission = Color(0.4, 0.8, 1.0)
	ring.material_override = rmat
	ring.position = Vector3(6.0, 0.5, 2.0)
	group.add_child(ring)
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
