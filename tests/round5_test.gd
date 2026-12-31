extends Node
## Round 5 test: region, village, dungeon, boss, quest data, secret count, fast travel, save/load round trip.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# Region scene loads
	var region = load("res://scenes/world/thunder_steppe.tscn")
	_check(region != null, "thunder steppe region scene loads")
	if region != null:
		var inst = region.instantiate()
		_check(inst != null, "thunder steppe region instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Village scene loads
	var village = load("res://scenes/world/windcall_camp.tscn")
	_check(village != null, "windcall camp village scene loads")
	if village != null:
		var inst = village.instantiate()
		_check(inst != null, "windcall camp village instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Dungeon scene loads
	var dungeon = load("res://scenes/dungeons/storm_cathedral.tscn")
	_check(dungeon != null, "storm cathedral dungeon scene loads")
	if dungeon != null:
		var inst = dungeon.instantiate()
		inst._ready()
		_check(inst != null, "storm cathedral instantiates")
		_check(inst.get("rooms").size() >= 4, "storm cathedral has 4 rooms")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Boss scene loads
	var boss_scene = load("res://scenes/bosses/storm_herald.tscn")
	_check(boss_scene != null, "storm herald boss scene loads")
	if boss_scene != null:
		var inst = boss_scene.instantiate()
		_check(inst != null, "storm herald instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Quest data
	var qm = get_node("/root/QuestManager")
	var new_quests := ["side_thunder_storm", "side_thunder_stones", "side_thunder_glass", "side_thunder_camp"]
	for qid in new_quests:
		_check(qm.quests.has(qid), "quest exists: " + qid)

	# Secrets count
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 35, "secrets count includes 6 new (total %d)" % sm.fragments.size())

	# Enemy scripts
	var tc = load("res://scripts/enemies/thunder_crawler.gd")
	_check(tc != null and tc.can_instantiate(), "thunder crawler script loads")
	var gw = load("res://scripts/enemies/gale_wisp.gd")
	_check(gw != null and gw.can_instantiate(), "gale wisp script loads")

	# Fast travel on world map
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
				_check(wm.fast_travel_points.size() >= 5, "fast travel points on world map (%d)" % wm.fast_travel_points.size())
			winst.queue_free()
			await get_tree().process_frame

	# Save/load round trip with all five regions unlocked
	var save = get_node("/root/SaveManager")
	var data := {
		"player": {"position": [1.0, 2.0, 3.0], "health": 50.0},
		"quest": qm.save_data(),
		"unlocked_regions": ["Ashfall Reach", "Glass Fen", "Frostfall Shelf", "Drowned Market", "Thunder Steppe"],
	}
	var saved_ok = save.save_slot(1, data)
	_check(saved_ok, "save slot ok")
	var loaded = save.load_slot(1)
	_check(not loaded.is_empty(), "load slot ok")
	var regions_loaded: Array = loaded.get("unlocked_regions", [])
	_check(regions_loaded.size() == 5, "all five regions unlocked round trip (%d)" % regions_loaded.size())
	for r in ["Ashfall Reach", "Glass Fen", "Frostfall Shelf", "Drowned Market", "Thunder Steppe"]:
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