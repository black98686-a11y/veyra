extends Node
## Ashfall test: region, village, dungeon and boss load; quest data and secrets count.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# --- Region / village / dungeon / boss scenes load ---
	var region = load("res://scenes/world/ashfall_reach.tscn")
	_check(region != null, "ashfall region scene loads")
	if region != null:
		var inst = region.instantiate()
		_check(inst != null, "ashfall region instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var village = load("res://scenes/world/cinderhold.tscn")
	_check(village != null, "cinderhold village scene loads")
	if village != null:
		var inst = village.instantiate()
		_check(inst != null, "cinderhold village instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var dungeon = load("res://scenes/dungeons/ember_vault.tscn")
	_check(dungeon != null, "ember vault dungeon scene loads")
	if dungeon != null:
		var inst = dungeon.instantiate()
		inst._ready()
		_check(inst != null, "ember vault instantiates")
		_check(inst.get("rooms").size() >= 4, "ember vault has 4 rooms")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var boss_scene = load("res://scenes/bosses/cinder_warden.tscn")
	_check(boss_scene != null, "cinder warden boss scene loads")
	if boss_scene != null:
		var inst = boss_scene.instantiate()
		_check(inst != null, "cinder warden instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# --- Quest data ---
	var qm = get_node("/root/QuestManager")
	var new_quests := ["main_ash", "side_ember", "side_watchtower", "side_ash_glass"]
	for qid in new_quests:
		_check(qm.quests.has(qid), "quest exists: " + qid)

	# --- Secrets count ---
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 11, "secrets count includes 6 new (total %d)" % sm.fragments.size())

	# --- Enemy scripts compile/load ---
	var ac = load("res://scripts/enemies/ash_crawler.gd")
	_check(ac != null and ac.can_instantiate(), "ash crawler script loads")
	var ew = load("res://scripts/enemies/ember_wisp.gd")
	_check(ew != null and ew.can_instantiate(), "ember wisp script loads")

	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)