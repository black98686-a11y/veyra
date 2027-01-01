extends Node
## Grid inventory with 24 slots, stacking, sorting and item descriptions.

const SLOT_COUNT: int = 24
const ITEMS_PATH: String = "res://data/items.json"

var slots: Array = []
var _items: Dictionary = {}

signal inventory_changed
signal item_added(item_id: String, count: int)
signal item_removed(item_id: String, count: int)

func _ready() -> void:
	_load_items()
	_ensure_slots()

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

func _ensure_slots() -> void:
	while slots.size() < SLOT_COUNT:
		slots.append({"item": "", "count": 0})

func get_item_data(item_id: String) -> Dictionary:
	if _items.has(item_id):
		return _items[item_id]
	return {}

func get_stack_size(item_id: String) -> int:
	var d := get_item_data(item_id)
	return int(d.get("stack", 1))

func add_item(item_id: String, count: int = 1) -> bool:
	if count <= 0:
		return true
	if not _items.has(item_id):
		return false
	_ensure_slots()
	var stack_size := get_stack_size(item_id)
	var remaining := count
	for i in slots.size():
		if remaining <= 0:
			break
		var slot: Dictionary = slots[i]
		if slot["item"] == item_id and int(slot["count"]) < stack_size:
			var space: int = stack_size - int(slot["count"])
			var add: int = min(remaining, space)
			slot["count"] = int(slot["count"]) + add
			remaining -= add
	for i in slots.size():
		if remaining <= 0:
			break
		var slot: Dictionary = slots[i]
		if slot["item"] == "":
			var add: int = min(remaining, stack_size)
			slot["item"] = item_id
			slot["count"] = add
			remaining -= add
	if remaining > 0:
		return false
	_sync_quest_manager()
	inventory_changed.emit()
	item_added.emit(item_id, count)
	if has_node("/root/AudioDirector"):
		if item_id == "coins":
			get_node("/root/AudioDirector").play_sfx(&"coin_pickup")
		else:
			get_node("/root/AudioDirector").play_sfx(&"item_pickup")
	return true

func remove_item(item_id: String, count: int = 1) -> bool:
	if count <= 0:
		return true
	var have := get_count(item_id)
	if have < count:
		return false
	var remaining := count
	for i in slots.size():
		if remaining <= 0:
			break
		var slot: Dictionary = slots[i]
		if slot["item"] == item_id:
			var take: int = min(remaining, int(slot["count"]))
			slot["count"] = int(slot["count"]) - take
			remaining -= take
			if int(slot["count"]) <= 0:
				slot["item"] = ""
				slot["count"] = 0
	_sync_quest_manager()
	inventory_changed.emit()
	item_removed.emit(item_id, count)
	return true

func get_count(item_id: String) -> int:
	var total := 0
	for slot in slots:
		if slot["item"] == item_id:
			total += int(slot["count"])
	return total

func sort_inventory() -> void:
	var filled: Array = []
	var empty: Array = []
	for slot in slots:
		if slot["item"] == "":
			empty.append({"item": "", "count": 0})
		else:
			filled.append(slot)
	filled.sort_custom(func(a, b):
		var da := get_item_data(a["item"])
		var db := get_item_data(b["item"])
		var ta := String(da.get("type", ""))
		var tb := String(db.get("type", ""))
		if ta != tb:
			return ta < tb
		return String(da.get("name", a["item"])) < String(db.get("name", b["item"]))
	)
	slots.clear()
	for s in filled:
		slots.append(s)
	for s in empty:
		slots.append(s)
	while slots.size() < SLOT_COUNT:
		slots.append({"item": "", "count": 0})
	_sync_quest_manager()
	inventory_changed.emit()

func get_description(item_id: String) -> String:
	var d := get_item_data(item_id)
	return String(d.get("description", ""))

func get_icon_path(item_id: String) -> String:
	var d := get_item_data(item_id)
	return String(d.get("icon", ""))

func clear() -> void:
	slots.clear()
	_ensure_slots()
	_sync_quest_manager()
	inventory_changed.emit()

func to_dict() -> Dictionary:
	var out: Array = []
	for slot in slots:
		out.append({"item": slot["item"], "count": slot["count"]})
	return {"slots": out}

func from_dict(data: Dictionary) -> void:
	slots.clear()
	if data.has("slots") and data["slots"] is Array:
		for s in data["slots"]:
			slots.append({"item": String(s.get("item", "")), "count": int(s.get("count", 0))})
	_ensure_slots()
	_sync_quest_manager()
	inventory_changed.emit()

func _sync_quest_manager() -> void:
	if not has_node("/root/QuestManager"):
		return
	var qm = get_node("/root/QuestManager")
	qm.player_coins = get_count("coins")
	qm.lantern_fuel = float(get_count("lantern_fuel"))
	var mats := ["iron", "herb", "pearl", "relic", "tideglass", "lanternfruit", "saltglass", "starglass"]
	var dict: Dictionary = {}
	for m in mats:
		dict[m] = get_count(m)
	qm.crafting_materials = dict