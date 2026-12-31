extends Node
## Three save slots with safe load and autosave.

const SAVE_VERSION: int = 1
const SLOT_COUNT: int = 3

signal save_completed(slot: int, ok: bool)
signal load_completed(slot: int, ok: bool)

func _ready() -> void:
	pass

func slot_path(slot: int) -> String:
	return "user://save_slot_%d.json" % slot

func save_slot(slot: int, data: Dictionary) -> bool:
	if slot < 0 or slot >= SLOT_COUNT:
		return false
	var payload := data.duplicate(true)
	payload["version"] = SAVE_VERSION
	payload["saved_at"] = Time.get_unix_time_from_system()
	var file := FileAccess.open(slot_path(slot), FileAccess.WRITE)
	if file == null:
		save_completed.emit(slot, false)
		return false
	file.store_string(JSON.stringify(payload))
	file.close()
	save_completed.emit(slot, true)
	return true

func load_slot(slot: int) -> Dictionary:
	if slot < 0 or slot >= SLOT_COUNT:
		return {}
	if not FileAccess.file_exists(slot_path(slot)):
		return {}
	var file := FileAccess.open(slot_path(slot), FileAccess.READ)
	if file == null:
		return {}
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		push_warning("SaveManager: corrupt save in slot %d" % slot)
		return {}
	var data = json.data
	if not (data is Dictionary):
		push_warning("SaveManager: invalid save in slot %d" % slot)
		return {}
	var out: Dictionary = data
	if not out.has("version"):
		out["version"] = 0
	if not out.has("player"):
		out["player"] = {"position": [0.0, 0.0, 0.0], "health": 100.0}
	if not out.has("inventory"):
		out["inventory"] = {"slots": []}
	if not out.has("equipment"):
		out["equipment"] = {"equipped": {"lantern": "", "cloak": "", "charm": ""}}
	if not out.has("skills"):
		out["skills"] = {"skill_points": 0, "unlocked": []}
	if not out.has("quest"):
		out["quest"] = {}
	if not out.has("kindled_beacons"):
		out["kindled_beacons"] = []
	if not out.has("secrets"):
		out["secrets"] = {"collected": []}
	if not out.has("game_finished"):
		out["game_finished"] = false
	if not out.has("post_game_objectives"):
		out["post_game_objectives"] = []
	if not out.has("game_plus"):
		out["game_plus"] = false
	if not out.has("game_plus_active"):
		out["game_plus_active"] = false
	load_completed.emit(slot, true)
	return out

func delete_slot(slot: int) -> void:
	if slot < 0 or slot >= SLOT_COUNT:
		return
	var path := slot_path(slot)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func has_slot(slot: int) -> bool:
	return slot >= 0 and slot < SLOT_COUNT and FileAccess.file_exists(slot_path(slot))

func autosave(world = null) -> void:
	var data := collect_state(world)
	save_slot(0, data)

func collect_state(world = null) -> Dictionary:
	var data: Dictionary = {}
	var pos := [0.0, 0.0, 0.0]
	var health := 100.0
	if has_node("/root/Player"):
		var p = get_node("/root/Player")
		if p != null:
			pos = [p.global_position.x, p.global_position.y, p.global_position.z]
			if "health" in p:
				health = float(p.health)
	data["player"] = {"position": pos, "health": health}
	if has_node("/root/QuestManager"):
		data["quest"] = get_node("/root/QuestManager").save_data()
	if has_node("/root/InventoryManager"):
		data["inventory"] = get_node("/root/InventoryManager").to_dict()
	if has_node("/root/EquipmentManager"):
		data["equipment"] = get_node("/root/EquipmentManager").to_dict()
	if has_node("/root/SkillManager"):
		data["skills"] = get_node("/root/SkillManager").to_dict()
	var lit: Array = []
	var count := 0
	if world != null and "beacons" in world:
		for b in world.beacons:
			if b != null and b.lit:
				lit.append(String(b.beacon_name))
				count += 1
	data["kindled_beacons"] = lit
	data["beacons_lit"] = count
	if has_node("/root/SecretManager"):
		data["secrets"] = get_node("/root/SecretManager").to_dict()
	data["game_finished"] = false
	data["post_game_objectives"] = ["Help villagers", "Find secrets"]
	var gp: bool = false
	if has_node("/root/QuestManager"):
		var qm = get_node("/root/QuestManager")
		gp = (qm.chosen_ending != "")
	data["game_plus"] = gp
	data["game_plus_active"] = gp
	return data

func apply_state(data: Dictionary, world = null) -> void:
	if data.is_empty():
		return
	if data.has("player") and has_node("/root/Player"):
		var p = get_node("/root/Player")
		var pdata: Dictionary = data["player"]
		if pdata.has("position") and pdata["position"] is Array:
			var arr: Array = pdata["position"]
			if arr.size() >= 3:
				p.global_position = Vector3(float(arr[0]), float(arr[1]), float(arr[2]))
		if pdata.has("health") and "health" in p:
			p.health = float(pdata["health"])
	if data.has("quest") and has_node("/root/QuestManager"):
		get_node("/root/QuestManager").load_data(data["quest"])
	if data.has("inventory") and has_node("/root/InventoryManager"):
		get_node("/root/InventoryManager").from_dict(data["inventory"])
	if data.has("equipment") and has_node("/root/EquipmentManager"):
		get_node("/root/EquipmentManager").from_dict(data["equipment"])
	if data.has("skills") and has_node("/root/SkillManager"):
		get_node("/root/SkillManager").from_dict(data["skills"])
	if data.has("secrets") and has_node("/root/SecretManager"):
		get_node("/root/SecretManager").from_dict(data["secrets"])
	if data.has("kindled_beacons") and world != null and "beacons" in world:
		var names: Array = data["kindled_beacons"]
		for b in world.beacons:
			if b != null and names.has(b.beacon_name):
				b.force_lit()
	if has_node("/root/QuestManager") and data.has("quest"):
		var qdata: Dictionary = data["quest"]
		var qm = get_node("/root/QuestManager")
		if qdata.has("epilogue"):
			qm.epilogue_text = String(qdata["epilogue"])
		if qdata.has("ending"):
			qm.chosen_ending = String(qdata["ending"])

func is_game_plus(data: Dictionary) -> bool:
	if data.has("game_plus"):
		return bool(data["game_plus"])
	if data.has("game_plus_active"):
		return bool(data["game_plus_active"])
	return false

func is_game_plus_active(data: Dictionary) -> bool:
	if data.has("game_plus_active"):
		return bool(data["game_plus_active"])
	if data.has("game_plus"):
		return bool(data["game_plus"])
	return false
