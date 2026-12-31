extends Node
## Save test: write, load fresh, compare fields.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	var save = get_node("/root/SaveManager")
	var inv = get_node("/root/InventoryManager")
	var equip = get_node("/root/EquipmentManager")
	var skills = get_node("/root/SkillManager")
	var qm = get_node("/root/QuestManager")
	inv.clear()
	inv.add_item("iron", 4)
	inv.add_item("coins", 7)
	skills.grant_points(2)
	skills.unlock("dash_trail")
	var data := {
		"player": {"position": [1.0, 2.0, 3.0], "health": 42.0},
		"quest": qm.save_data(),
		"inventory": inv.to_dict(),
		"equipment": equip.to_dict(),
		"skills": skills.to_dict(),
		"kindled_beacons": ["Beacon 2"],
		"beacons_lit": 1
	}
	var saved_ok = save.save_slot(1, data)
	_check(saved_ok, "save slot ok")
	var loaded = save.load_slot(1)
	_check(not loaded.is_empty(), "load slot ok")
	_check(int(loaded.get("version", 0)) == 1, "version present")
	var p_loaded: Dictionary = loaded.get("player", {})
	_check(float(p_loaded.get("health", 0)) == 42.0, "health matches")
	var pos: Array = p_loaded.get("position", [])
	_check(pos.size() == 3 and float(pos[0]) == 1.0 and float(pos[1]) == 2.0 and float(pos[2]) == 3.0, "position matches")
	var inv_loaded: Dictionary = loaded.get("inventory", {})
	var loaded_slots: Array = inv_loaded.get("slots", [])
	_check(loaded_slots.size() == 24, "inventory slot count matches")
	_check(loaded_slots.size() > 0 and int(loaded_slots[0].get("count", 0)) == 4, "inventory iron count matches")
	_check(loaded_slots.size() > 1 and int(loaded_slots[1].get("count", 0)) == 7, "inventory coins count matches")
	var skills_loaded: Dictionary = loaded.get("skills", {})
	_check(int(skills_loaded.get("skill_points", -1)) == skills.skill_points, "skill points match")
	var ul = skills_loaded.get("unlocked", [])
	_check(ul is Array and (ul as Array).has("dash_trail"), "skills match")
	var beacons_loaded: Array = loaded.get("kindled_beacons", [])
	_check(beacons_loaded.has("Beacon 2"), "beacons match")
	save.delete_slot(2)
	var f := FileAccess.open("user://save_slot_2.json", FileAccess.WRITE)
	if f != null:
		f.store_string("{not json")
		f.close()
	var corrupt = save.load_slot(2)
	_check(corrupt.is_empty(), "corrupt save returns empty")
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
