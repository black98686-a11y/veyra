extends Node
## Round 3 test: region, village, dungeon, boss, quest data, secret count, fast travel, save/load round trip.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# --- Region scene loads ---
	var region = load("res://scenes/world/frostfall_shelf.tscn")
	_check(region != null, "frostfall region scene loads")
	if region != null:
		var inst = region.instantiate()
		_check(inst != null, "frostfall region instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# --- Village scene loads ---
	var village = load("res://scenes/world/hearthstone.tscn")
	_check(village != null, "hearthstone village scene loads")
	if village != null:
		var inst = village.instantiate()
		_check(inst != null, "hearthstone village instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# --- Dungeon scene loads ---
	var dungeon = load("res://scenes/dungeons/icebound_vault.tscn")
	_check(dungeon != null, "icebound vault dungeon scene loads")
	if dungeon != null:
		var inst = dungeon.instantiate()
		inst._ready()
		_check(inst != null, "icebound vault instantiates")
		_check(inst.get("rooms").size() >= 4, "icebound vault has 4 rooms")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# --- Boss scene loads ---
	var boss_scene = load("res://scenes/bosses/hoarfrost_chorister.tscn")
	_check(boss_scene != null, "hoarfrost chorister boss scene loads")
	if boss_scene != null:
		var inst = boss_scene.instantiate()
		_check(inst != null, "hoarfrost chorister instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# --- Quest data ---
	var qm = get_node("/root/QuestManager")
	var new_quests := ["side_frost_ice", "side_frost_herb", "side_frost_fish", "side_frost_choice"]
	for qid in new_quests:
		_check(qm.quests.has(qid), "quest exists: " + qid)

	# --- Secrets count ---
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 23, "secrets count includes 6 new (total %d)" % sm.fragments.size())

	# --- Enemy scripts compile/load ---
	var fc = load("res://scripts/enemies/frost_crawler.gd")
	_check(fc != null and fc.can_instantiate(), "frost crawler script loads")
	var iw = load("res://scripts/enemies/ice_wisp.gd")
	_check(iw != null and iw.can_instantiate(), "ice wisp script loads")

	# --- Fast travel points on world map ---
	var world = load("res://scenes/world/main_world.tscn")
	_check(world != null, "main world scene loads")
	if world != null:
		var winst = world.instantiate()
		_check(winst != null, "main world instantiates")
		if winst != null:
			add_child(winst)
			await get_tree().process_frame
			await get_tree().process_frame
			var wm = _find_world_map(winst)
			_check(wm != null, "world map panel exists")
			if wm != null:
				_check(wm.fast_travel_points.size() >= 3, "fast travel points on world map (%d)" % wm.fast_travel_points.size())
			winst.queue_free()
			await get_tree().process_frame

	# --- Save/load round trip with all three regions unlocked ---
	var save = get_node("/root/SaveManager")
	var data := {
		"player": {"position": [1.0, 2.0, 3.0], "health": 50.0},
		"quest": qm.save_data(),
		"unlocked_regions": ["Ashfall Reach", "Glass Fen", "Frostfall Shelf"],
	}
	var saved_ok = save.save_slot(1, data)
	_check(saved_ok, "save slot ok")
	var loaded = save.load_slot(1)
	_check(not loaded.is_empty(), "load slot ok")
	var regions_loaded: Array = loaded.get("unlocked_regions", [])
	_check(regions_loaded.size() == 3, "all three regions unlocked round trip (%d)" % regions_loaded.size())
	for r in ["Ashfall Reach", "Glass Fen", "Frostfall Shelf"]:
		_check(regions_loaded.has(r), "region recorded: " + r)

	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _find_world_map(root: Node) -> Node:
	for c in root.get_children():
		if c is WorldMapPanel:
			return c
		var r = _find_world_map(c)
		if r != null:
			return r
	return null

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)