extends Node
## Round 10 test: region loads, village loads, dungeon loads, boss loads and phases run, quest data present, secret count, enemy scripts load, save/load round trip with all eight regions unlocked.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# Region scene loads
	var region = load("res://scenes/world/saltwind_terraces.tscn")
	_check(region != null, "saltwind terraces region scene loads")
	if region != null:
		var inst = region.instantiate()
		_check(inst != null, "saltwind terraces region instantiates")
		if inst != null:
			_check(inst.get("region_name") == "The Saltwind Terraces", "saltwind terraces region name")
			_check(inst.get("safe_path").size() >= 2, "saltwind terraces has a safe path")
			_check(inst.get("terrace_count") >= 1, "saltwind terraces are built")
			inst.enter()
			_check(inst.is_unlocked, "saltwind terraces unlocks on arrival")
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Wind tide shifts on a timer
	var terraces = load("res://scripts/world/saltwind_terraces.gd")
	_check(terraces != null and terraces.can_instantiate(), "saltwind terraces script loads")
	if terraces != null:
		var t = terraces.new()
		t._process(6.1)
		_check(t.wind_tide_strength > 0.0, "wind tide shifts over time")
		t.free()

	# Village scene loads
	var village = load("res://scenes/world/brinewatch.tscn")
	_check(village != null, "brinewatch village scene loads")
	if village != null:
		var inst = village.instantiate()
		_check(inst != null, "brinewatch village instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			_check(inst.get("npcs").size() == 5, "brinewatch has 5 NPCs (%d)" % inst.get("npcs").size())
			inst.unlock_fast_travel()
			_check(inst.get_node("FastTravelPoint").get_meta("unlocked") == true, "brinewatch fast travel unlocks")
			inst.queue_free()
			await get_tree().process_frame

	# Dungeon scene loads
	var dungeon = load("res://scenes/dungeons/brine_kiln.tscn")
	_check(dungeon != null, "brine kiln dungeon scene loads")
	if dungeon != null:
		var inst = dungeon.instantiate()
		_check(inst != null, "brine kiln instantiates")
		if inst != null:
			inst._ready()
			_check(inst.get("rooms").size() >= 4, "brine kiln has 4 rooms")
			_check(inst.get("gust_tide_hazard") == true, "gust tide hazard present")
			inst.trigger_gust_tide()
			inst.shift_gust(1.0)
			_check(inst.get("gusts_survived") >= 1, "gust tide hazard triggers")
			inst.shelter_from_gust()
			_check(inst.get("sheltered") == true, "gust shelter works")
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Boss scene loads
	var boss_scene = load("res://scenes/bosses/saltwind_matron.tscn")
	_check(boss_scene != null, "saltwind matron boss scene loads")
	if boss_scene != null:
		var inst = boss_scene.instantiate()
		_check(inst != null, "saltwind matron instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Boss phases run
	var boss_script = load("res://scripts/bosses/saltwind_matron.gd")
	_check(boss_script != null and boss_script.can_instantiate(), "saltwind matron script loads")
	if boss_script != null:
		var b = boss_script.new()
		_check(b != null, "saltwind matron script instantiates")
		if b != null:
			for p in [1, 2, 3]:
				b.run_phase(p)
				_check(b.phase == p, "phase %d active" % p)
				_check(b.lantern_drain >= 0.0, "lantern drain present phase %d" % p)
			_check(b.unique_drop == "saltglass_heart", "unique drop saltglass_heart")
			_check(b.music_cue == "boss", "music cue from existing boss track")
			b.run_pattern("gust_sweep")
			_check(b.is_staggered and b.stagger_timer > 0.0, "stagger window opens")
			b.free()

	# Quest data
	var qm = get_node("/root/QuestManager")
	var new_quests := ["side_terrace_gust", "side_terrace_salt", "side_terrace_glass", "side_terrace_favour"]
	for qid in new_quests:
		_check(qm.quests.has(qid), "quest exists: " + qid)

	# Secrets count
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 63, "secrets count includes 6 new (total %d)" % sm.fragments.size())
	for i in range(58, 64):
		_check(sm.fragments.has("secret_%d" % i), "secret exists: secret_%d" % i)

	# New material
	var inv = get_node("/root/InventoryManager")
	_check(not inv.get_item_data("saltglass").is_empty(), "saltglass material exists")

	# Dialogue for the five new NPCs
	for npc_id in ["warden_terrace", "smith_terrace", "herbalist_terrace", "windreader_terrace", "elder_terrace"]:
		var entry: Dictionary = DialogueManager.dialogue_data.get(npc_id, {})
		_check(entry.has("nodes") and entry["nodes"].has("start"), "dialogue present: " + npc_id)

	# Enemy scripts
	var sc = load("res://scripts/enemies/saltglass_crawler.gd")
	_check(sc != null and sc.can_instantiate(), "saltglass crawler script loads")
	var sw = load("res://scripts/enemies/saltwind_wisp.gd")
	_check(sw != null and sw.can_instantiate(), "saltwind wisp script loads")
	if sc != null:
		var e = sc.new()
		_check(e.respawn_enabled == true, "saltglass crawler respawns")
		e.free()
	if sw != null:
		var e2 = sw.new()
		_check(e2.respawn_enabled == true, "saltwind wisp respawns")
		e2.free()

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
				_check(wm.fast_travel_points.size() >= 8, "fast travel points on world map (%d)" % wm.fast_travel_points.size())
				_check(wm.fast_travel_points.has(WorldLayout.BRINEWATCH_CENTER), "brinewatch fast travel point on world map")
			_check(winst.get_node_or_null("SaltwindTerraces") != null, "saltwind terraces placed in main world")
			_check(winst.get_node_or_null("Brinewatch") != null, "brinewatch placed in main world")
			winst.queue_free()
			await get_tree().process_frame

	# Save/load round trip with all eight regions unlocked
	var save = get_node("/root/SaveManager")
	var regions := ["Ashfall Reach", "Glass Fen", "Frostfall Shelf", "Drowned Market", "Thunder Steppe", "Sunken Crown Spire", "The Lantern Orchard", "The Saltwind Terraces"]
	var data := {
		"player": {"position": [1.0, 2.0, 3.0], "health": 50.0},
		"quest": qm.save_data(),
		"unlocked_regions": regions,
	}
	var saved_ok = save.save_slot(1, data)
	_check(saved_ok, "save slot ok")
	var loaded = save.load_slot(1)
	_check(not loaded.is_empty(), "load slot ok")
	var regions_loaded: Array = loaded.get("unlocked_regions", [])
	_check(regions_loaded.size() == 8, "all eight regions unlocked round trip (%d)" % regions_loaded.size())
	for r in regions:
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
