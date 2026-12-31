extends Node
## Equipment slots: lantern, cloak, charm. Applies stat changes.

const ITEMS_PATH: String = "res://data/items.json"

var equipped: Dictionary = {"lantern": "", "cloak": "", "charm": ""}
var _items: Dictionary = {}

signal equipment_changed(slot: String, item_id: String)

func _ready() -> void:
	_load_items()

func _load_items() -> void:
	if not FileAccess.file_exists(ITEMS_PATH):
		return
	var file := FileAccess.open(ITEMS_PATH, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return
	var data = json.data
	if data is Dictionary and data.has("items"):
		_items = data["items"]

func get_item_data(item_id: String) -> Dictionary:
	if _items.has(item_id):
		return _items[item_id]
	return {}

func get_slot(item_id: String) -> String:
	return String(get_item_data(item_id).get("slot", ""))

func can_equip(item_id: String) -> bool:
	var slot := get_slot(item_id)
	return slot != "" and equipped.has(slot)

func equip(item_id: String) -> bool:
	var slot := get_slot(item_id)
	if slot == "" or not equipped.has(slot):
		return false
	if has_node("/root/InventoryManager"):
		var inv = get_node("/root/InventoryManager")
		if not inv.remove_item(item_id, 1):
			if equipped[slot] != item_id:
				return false
	var old := String(equipped[slot])
	if old != "" and old != item_id and has_node("/root/InventoryManager"):
		get_node("/root/InventoryManager").add_item(old, 1)
	equipped[slot] = item_id
	_apply_stats()
	equipment_changed.emit(slot, item_id)
	return true

func unequip(slot: String) -> bool:
	if not equipped.has(slot):
		return false
	var item_id := String(equipped[slot])
	if item_id == "":
		return false
	if has_node("/root/InventoryManager"):
		if not get_node("/root/InventoryManager").add_item(item_id, 1):
			return false
	equipped[slot] = ""
	_apply_stats()
	equipment_changed.emit(slot, "")
	return true

func get_stat(stat_name: String) -> float:
	var total := 0.0
	for slot in equipped.keys():
		var item_id := String(equipped[slot])
		if item_id == "":
			continue
		var stats = get_item_data(item_id).get("stats", {})
		if stats is Dictionary and stats.has(stat_name):
			total += float(stats[stat_name])
	return total

func get_compare_text(item_id: String) -> String:
	var slot := get_slot(item_id)
	if slot == "":
		return ""
	var current := String(equipped[slot])
	var lines: Array[String] = []
	lines.append("Compare: " + String(get_item_data(item_id).get("name", item_id)))
	if current != "":
		lines.append("Current: " + String(get_item_data(current).get("name", current)))
	for stat in ["light_radius", "damage", "defence", "burn_rate"]:
		var newv := 0.0
		var stats = get_item_data(item_id).get("stats", {})
		if stats is Dictionary and stats.has(stat):
			newv = float(stats[stat])
		var oldv := 0.0
		if current != "":
			var ostats = get_item_data(current).get("stats", {})
			if ostats is Dictionary and ostats.has(stat):
				oldv = float(ostats[stat])
		if newv != 0.0 or oldv != 0.0:
			lines.append("%s: %+.1f vs %+.1f" % [stat, newv, oldv])
	return "\n".join(lines)

func _apply_stats() -> void:
	if not has_node("/root/Player"):
		return
	var p = get_node("/root/Player")
	if p == null:
		return
	if "equipment_damage_bonus" in p:
		p.equipment_damage_bonus = get_stat("damage")
	if "equipment_defence" in p:
		p.equipment_defence = get_stat("defence")
	if "equipment_light_radius" in p:
		p.equipment_light_radius = get_stat("light_radius")
	if "equipment_burn_rate" in p:
		p.equipment_burn_rate = get_stat("burn_rate")

func to_dict() -> Dictionary:
	return {"equipped": equipped.duplicate()}

func from_dict(data: Dictionary) -> void:
	if data.has("equipped") and data["equipped"] is Dictionary:
		for k in equipped.keys():
			if data["equipped"].has(k):
				equipped[k] = String(data["equipped"][k])
	_apply_stats()
