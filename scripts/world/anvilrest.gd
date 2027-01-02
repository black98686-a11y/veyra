extends Node3D
## Anvilrest: a terraced mining settlement on the Iron Steps.

const VILLAGE_NAME: String = "Anvilrest"

var village_name: String = VILLAGE_NAME
var npcs: Array = []

func _ready() -> void:
	add_to_group("villages")
	add_to_group("anvilrest")
	_build_npcs()
	_build_landmarks()
	_build_fast_travel_point()

func _build_npcs() -> void:
	var sets: Array = [
		{"id": "rail_keeper_dorn", "name": "Rail Keeper Dorn", "role": "Rail Keeper", "dlg": "start"},
		{"id": "ore_sorter_pia", "name": "Ore Sorter Pia", "role": "Ore Sorter", "dlg": "start"},
		{"id": "lift_hand_baku", "name": "Lift Hand Baku", "role": "Lift Hand", "dlg": "start"},
		{"id": "smith_renu", "name": "Smith Renu", "role": "Smith", "dlg": "start"},
		{"id": "elder_ghosh", "name": "Elder Ghosh", "role": "Elder", "dlg": "start"},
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
	var frame := MeshInstance3D.new()
	frame.name = "MineHeadFrame"
	var fbox := BoxMesh.new()
	fbox.size = Vector3(3.0, 4.0, 3.0)
	frame.mesh = fbox
	var fmat := StandardMaterial3D.new()
	fmat.albedo_color = Color(0.35, 0.3, 0.25)
	fmat.roughness = 0.9
	frame.material_override = fmat
	frame.position = Vector3(0.0, 2.0, 0.0)
	group.add_child(frame)
	var cart := MeshInstance3D.new()
	cart.name = "RustedOreCart"
	var cbox := BoxMesh.new()
	cbox.size = Vector3(2.0, 1.2, 1.5)
	cart.mesh = cbox
	var cmat := StandardMaterial3D.new()
	cmat.albedo_color = Color(0.45, 0.25, 0.15)
	cmat.roughness = 0.95
	cart.material_override = cmat
	cart.position = Vector3(8.0, 0.6, 4.0)
	group.add_child(cart)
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
