extends Node
## Manages dialogue trees loaded from data/dialogue.json.

signal dialogue_started(npc_id: String)
signal dialogue_line(speaker: String, text: String, choices: Array)
signal dialogue_ended

const DIALOGUE_DIR := "res://data/dialogue"
const DIALOGUE_PATH := "res://data/dialogue.json"
const DIALOGUE_FILE_ORDER := ["core.json", "fen.json", "frost.json", "drowned.json", "steppe.json", "spire.json", "orchard.json", "terraces.json", "observatory.json", "starfall.json"]

var dialogue_data: Dictionary = {}
var current_npc: String = ""
var current_node: String = ""

func _ready() -> void:
	_load()

func _load() -> void:
	var files: Array[String] = []
	var dir := DirAccess.open(DIALOGUE_DIR)
	if dir != null:
		dir.list_dir_begin()
		var n := dir.get_next()
		while n != "":
			if (not dir.current_is_dir()) and n.ends_with(".json"):
				files.append(n)
			n = dir.get_next()
		dir.list_dir_end()
	if not files.is_empty():
		var ordered: Array[String] = []
		for wanted in DIALOGUE_FILE_ORDER:
			if files.has(wanted):
				ordered.append(wanted)
				files.erase(wanted)
		files.sort()
		for f in files:
			ordered.append(f)
		for f in ordered:
			_load_dialogue_file(DIALOGUE_DIR + "/" + f)
		return
	# Fallback to the single big file.
	if not FileAccess.file_exists(DIALOGUE_PATH):
		return
	var file := FileAccess.open(DIALOGUE_PATH, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("DialogueManager: parse error")
		return
	var data = json.data
	if data is Dictionary:
		dialogue_data = data


func _load_dialogue_file(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_error("DialogueManager: parse error " + path)
		return
	var data = json.data
	if data is Dictionary:
		for k in data:
			dialogue_data[k] = data[k]

func start_dialogue(npc_id: String, start_node: String = "start") -> void:
	if not dialogue_data.has(npc_id):
		return
	current_npc = npc_id
	current_node = start_node
	if has_node("/root/AudioDirector"):
		get_node("/root/AudioDirector").play_sfx(&"dialogue_open")
	dialogue_started.emit(npc_id)
	_show_current()

func _show_current() -> void:
	var npc_dialogue = dialogue_data.get(current_npc, {})
	var nodes = npc_dialogue.get("nodes", {})
	var node = nodes.get(current_node, {})
	if node.is_empty():
		end_dialogue()
		return
	var speaker: String = node.get("speaker", current_npc)
	var text: String = node.get("text", "")
	var choices: Array = node.get("choices", [])
	var filtered: Array = []
	for c in choices:
		if _check_condition(c.get("condition", {})):
			filtered.append(c)
	dialogue_line.emit(speaker, text, filtered)

func choose(choice_index: int) -> void:
	var npc_dialogue = dialogue_data.get(current_npc, {})
	var nodes = npc_dialogue.get("nodes", {})
	var node = nodes.get(current_node, {})
	var choices: Array = node.get("choices", [])
	var filtered: Array = []
	for c in choices:
		if _check_condition(c.get("condition", {})):
			filtered.append(c)
	if choice_index < 0 or choice_index >= filtered.size():
		return
	var chosen = filtered[choice_index]
	_apply_effects(chosen.get("effects", {}))
	if chosen.has("next"):
		current_node = chosen["next"]
		_show_current()
	else:
		end_dialogue()

func _check_condition(cond: Dictionary) -> bool:
	if cond.is_empty():
		return true
	if cond.has("quest_completed"):
		if not QuestManager.is_quest_completed(cond["quest_completed"]):
			return false
	if cond.has("quest_active"):
		if not QuestManager.is_quest_active(cond["quest_active"]):
			return false
	if cond.has("faction"):
		var f = cond["faction"]
		var val = cond.get("faction_min", 1)
		if QuestManager.faction_standing.get(f, 0) < val:
			return false
	return true

func _apply_effects(effects: Dictionary) -> void:
	if effects.has("start_quest"):
		QuestManager.start_quest(effects["start_quest"])
	if effects.has("complete_objective"):
		var parts = effects["complete_objective"].split(":")
		if parts.size() == 2:
			QuestManager.complete_objective(parts[0], parts[1])
	if effects.has("advance_quest"):
		QuestManager.advance_stage(effects["advance_quest"])
	if effects.has("faction"):
		QuestManager.set_faction(effects["faction"], effects.get("faction_value", 1))
	if effects.has("give_coins"):
		QuestManager.player_coins += effects["give_coins"]
	if effects.has("quest_branch"):
		var parts = effects["quest_branch"].split(":")
		if parts.size() == 2:
			QuestManager.record_quest_branch(parts[0], parts[1])

func end_dialogue() -> void:
	current_npc = ""
	current_node = ""
	dialogue_ended.emit()

func is_active() -> bool:
	return current_npc != ""