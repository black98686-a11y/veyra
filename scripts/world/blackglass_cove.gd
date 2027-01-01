extends Node3D
## Blackglass Cove: the village on the black glass coast.

const VILLAGE_NAME: String = "Blackglass Cove"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("blackglass_cove")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "warden_glass", "name": "Warden Glass", "role": "Village Warden", "dlg": "start"},
		{"id": "smith_shard", "name": "Smith Shard", "role": "Shop Keeper", "dlg": "start"},
		{"id": "herbalist_coast", "name": "Herbalist Coast", "role": "Herbalist", "dlg": "start"},
		{"id": "fisher_tide", "name": "Fisher Tide", "role": "Fisher", "dlg": "start"},
		{"id": "elder_glass", "name": "Elder Glass", "role": "Elder", "dlg": "start"},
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
	# A black glass obelisk.
	var obelisk := MeshInstance3D.new()
	obelisk.name = "GlassObelisk"
	var box := BoxMesh.new()
	box.size = Vector3(0.6, 3.0, 0.6)
	obelisk.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.07, 0.1)
	mat.metallic = 0.95
	mat.roughness = 0.05
	mat.emission_enabled = true
	mat.emission = Color(0.15, 0.25, 0.45)
	mat.emission_energy_multiplier = 0.6
	obelisk.material_override = mat
	obelisk.position = Vector3(12.0, 1.5, 0.0)
	group.add_child(obelisk)
	# A small tide pool marker.
	var pool := MeshInstance3D.new()
	pool.name = "TidePool"
	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.2
	cyl.bottom_radius = 1.2
	cyl.height = 0.1
	pool.mesh = cyl
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.1, 0.2, 0.35)
	pmat.metallic = 0.4
	pmat.roughness = 0.3
	pool.material_override = pmat
	pool.position = Vector3(-8.0, 0.05, 6.0)
	group.add_child(pool)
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