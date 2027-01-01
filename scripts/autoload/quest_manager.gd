extends Node
## Manages quests, objectives, journal and rewards.

signal quest_started(quest_id: String)
signal quest_completed(quest_id: String)
signal objective_updated(quest_id: String, objective_id: String)
signal faction_changed(faction: String, value: int)

const QUESTS_DIR := "res://data/quests"
const QUESTS_PATH := "res://data/quests.json"
const QUEST_FILE_ORDER := ["core.json", "ashfall.json", "fen.json", "frost.json", "drowned.json", "steppe.json", "spire.json", "orchard.json", "terraces.json", "observatory.json", "starfall.json"]

var quests: Dictionary = {}
var active_quests: Dictionary = {}
var completed_quests: Array[String] = []
var journal: Array[String] = []
var faction_standing: Dictionary = {"crown": 0, "shore": 0}
var quest_branches: Dictionary = {}
var epilogue_text: String = ""
var chosen_ending: String = ""
var endings: Dictionary = {}
var player_coins: int = 0
var 	crafting_materials: Dictionary = {"iron": 0, "herb": 0, "pearl": 0, "relic": 0, "tideglass": 0, "lanternfruit": 0, "saltglass": 0, "starglass": 0}
var lantern_fuel: float = 0.0

func _ready() -> void:
	_load_quests()

func _load_quests() -> void:
	var files: Array[String] = []
	var dir := DirAccess.open(QUESTS_DIR)
	if dir != null:
		dir.list_dir_begin()
		var n := dir.get_next()
		while n != "":
			if (not dir.current_is_dir()) and n.ends_with(".json"):
				files.append(n)
			n = dir.get_next()
		dir.list_dir_end()
	if not files.is_empty():
		# Load in a stable order so quest insertion order is preserved.
		var ordered: Array[String] = []
		for wanted in QUEST_FILE_ORDER:
			if files.has(wanted):
				ordered.append(wanted)
				files.erase(wanted)
		files.sort()
		for f in files:
			ordered.append(f)
		for f in ordered:
			_load_quests_file(QUESTS_DIR + "/" + f)
		return
	# Fallback to the single big file.
	if not FileAccess.file_exists(QUESTS_PATH):
		return
	var file := FileAccess.open(QUESTS_PATH, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("QuestManager: failed to parse quests.json")
		return
	var data = json.data
	if data is Dictionary and data.has("quests"):
		for q in data["quests"]:
			quests[q["id"]] = q


func _load_quests_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("QuestManager: failed to parse " + path)
		return
	var data = json.data
	if data is Dictionary and data.has("quests"):
		for q in data["quests"]:
			quests[q["id"]] = q

func start_quest(quest_id: String) -> bool:
	if not quests.has(quest_id):
		return false
	if active_quests.has(quest_id) or completed_quests.has(quest_id):
		return false
	var q = quests[quest_id]
	active_quests[quest_id] = {"stage": 0, "objectives": q["stages"][0]["objectives"].duplicate(true)}
	journal.append(q["title"] + ": " + q["stages"][0]["journal"])
	if has_node("/root/AudioDirector"):
		get_node("/root/AudioDirector").play_sfx(&"quest_accept")
	quest_started.emit(quest_id)
	return true

func advance_stage(quest_id: String) -> void:
	if not active_quests.has(quest_id):
		return
	var q = quests[quest_id]
	var state = active_quests[quest_id]
	state["stage"] += 1
	if state["stage"] >= q["stages"].size():
		_complete_quest(quest_id)
		return
	var stage = q["stages"][state["stage"]]
	state["objectives"] = stage["objectives"].duplicate(true)
	journal.append(q["title"] + ": " + stage["journal"])
	if state["objectives"].is_empty():
		_complete_quest(quest_id)

func complete_objective(quest_id: String, objective_id: String) -> void:
	if not active_quests.has(quest_id):
		return
	var state = active_quests[quest_id]
	for obj in state["objectives"]:
		if obj["id"] == objective_id:
			obj["done"] = true
	objective_updated.emit(quest_id, objective_id)
	var all_done := true
	for obj in state["objectives"]:
		if not obj.get("done", false):
			all_done = false
			break
	if all_done:
		advance_stage(quest_id)

func _complete_quest(quest_id: String) -> void:
	var q = quests[quest_id]
	active_quests.erase(quest_id)
	completed_quests.append(quest_id)
	if q.has("reward"):
		var r = q["reward"]
		if r.has("coins"):
			player_coins += r["coins"]
		if r.has("material"):
			var m = r["material"]
			if crafting_materials.has(m):
				crafting_materials[m] += r.get("amount", 1)
		if r.has("faction"):
			set_faction(r["faction"], r.get("faction_value", 1))
	journal.append(q["title"] + " completed.")
	if has_node("/root/AudioDirector"):
		get_node("/root/AudioDirector").play_sfx(&"quest_done")
	quest_completed.emit(quest_id)

func set_faction(faction: String, value: int) -> void:
	if not faction_standing.has(faction):
		faction_standing[faction] = 0
	faction_standing[faction] += value
	faction_changed.emit(faction, faction_standing[faction])

func record_quest_branch(quest_id: String, branch: String) -> void:
	quest_branches[quest_id] = branch

func choose_ending(ending: String) -> void:
	chosen_ending = ending
	record_quest_branch("main_finale", ending)
	write_epilogue(ending)

func set_ending(ending: String) -> void:
	choose_ending(ending)

func write_epilogue(ending: String) -> String:
	var text: String = _epilogue_for(ending)
	epilogue_text = text
	return text

func _epilogue_for(ending: String) -> String:
	match ending:
		"restore", "restore_crown", "keep", "light", "crown", "ascend":
			return "The crown rises. The kingdom wakes. The lantern-bearer restores the lost light."
		"release", "release_crown", "destroy", "dark", "abyss", "sunder", "sink":
			return "The crown sinks forever. The sea claims the old kingdom. The lantern-bearer walks free."
		_:
			return "The crown's fate is sealed. The epilogue is written in light."

func get_epilogue() -> String:
	return epilogue_text

func get_epilogue_text() -> String:
	return epilogue_text

func is_quest_active(quest_id: String) -> bool:
	return active_quests.has(quest_id)

func is_quest_completed(quest_id: String) -> bool:
	return completed_quests.has(quest_id)

func get_quest_state(quest_id: String) -> String:
	if completed_quests.has(quest_id):
		return "completed"
	if active_quests.has(quest_id):
		return "active"
	return "inactive"

func get_active_objectives(quest_id: String) -> Array:
	if not active_quests.has(quest_id):
		return []
	return active_quests[quest_id]["objectives"]

func save_data() -> Dictionary:
	return {
		"active": active_quests,
		"completed": completed_quests,
		"faction": faction_standing,
		"coins": player_coins,
		"materials": crafting_materials,
		"branches": quest_branches,
	}

func load_data(data: Dictionary) -> void:
	if data.has("active"):
		active_quests = data["active"]
	if data.has("completed"):
		completed_quests = data["completed"]
	if data.has("faction"):
		faction_standing = data["faction"]
	if data.has("coins"):
		player_coins = data["coins"]
	if data.has("materials"):
		crafting_materials = data["materials"]
	if data.has("branches"):
		quest_branches = data["branches"]

func give_loot(items: Array) -> void:
	for it in items:
		match it:
			"coins":
				if has_node("/root/InventoryManager"):
					get_node("/root/InventoryManager").add_item("coins", 10)
				else:
					player_coins += 10
			"lantern_fuel":
				if has_node("/root/InventoryManager"):
					get_node("/root/InventoryManager").add_item("lantern_fuel", 5)
				else:
					lantern_fuel += 5.0
			_:
				if has_node("/root/InventoryManager"):
					get_node("/root/InventoryManager").add_item(it, 1)
				elif crafting_materials.has(it):
					crafting_materials[it] += 1
	_sync_from_inventory()

func _sync_from_inventory() -> void:
	if not has_node("/root/InventoryManager"):
		return
	var inv = get_node("/root/InventoryManager")
	player_coins = inv.get_count("coins")
	lantern_fuel = float(inv.get_count("lantern_fuel"))
	var mats := ["iron", "herb", "pearl", "relic", "tideglass", "lanternfruit", "saltglass", "starglass"]
	for m in mats:
		crafting_materials[m] = inv.get_count(m)

func reset() -> void:
	active_quests.clear()
	completed_quests.clear()
	quest_branches.clear()
	journal.clear()
	faction_standing = {"crown": 0, "shore": 0}
	player_coins = 0
	crafting_materials = {"iron": 0, "herb": 0, "pearl": 0, "relic": 0, "tideglass": 0, "lanternfruit": 0, "saltglass": 0, "starglass": 0}
	lantern_fuel = 0.0
	if has_node("/root/InventoryManager"):
		get_node("/root/InventoryManager").clear()