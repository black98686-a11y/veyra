extends Node
## Round 9 test: region loads, village loads, dungeon loads, boss loads and phases run, quest data present, secret count, enemy scripts load, save/load round trip with all seven regions unlocked.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# Region scene loads
	var region = load("res://scenes/world/lantern_orchard.tscn")
	_check(region != null, "lantern orchard region scene loads")
	if region != null:
		var inst = region.instantiate()
		_check(inst != null, "lantern orchard region instantiates")
		if inst != null:
			_check(inst.get("region_name") == "The Lantern Orchard", "lantern orchard region name")
			_check(inst.get("safe_path").size() >= 2, "lantern orchard has a safe path")
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Village scene loads
	var village = load("res://scenes/world/fruitmere.tscn")
	_check(village != null, "fruitmere village scene loads")
	if village != null:
		var inst = village.instantiate()
		_check(inst != null, "fruitmere village instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			_check(inst.get("npcs").size() == 5, "fruitmere has 5 NPCs (%d)" % inst.get("npcs").size())
			inst.queue_free()
			await get_tree().process_frame

	# Dungeon scene loads
	var dungeon = load("res://scenes/dungeons/orchard_vault.tscn")
	_check(dungeon != null, "orchard vault dungeon scene loads")
	if dungeon != null:
		var inst = dungeon.instantiate()
		_check(inst != null, "orchard vault instantiates")
		if inst != null:
			inst._ready()
			_check(inst.get("rooms").size() >= 4, "orchard vault has 4 rooms")
			_check(inst.get("falling_fruit_hazard") == true, "falling fruit hazard present")
			inst.trigger_fruit_fall()
			inst.fall_fruit()
			_check(inst.get("fruits_fallen") >= 1, "falling fruit hazard triggers")
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Boss scene loads
	var boss_scene = load("res://scenes/bosses/orchard_keeper.tscn")
	_check(boss_scene != null, "orchard keeper boss scene loads")
	if boss_scene != null:
		var inst = boss_scene.instantiate()
		_check(inst != null, "orchard keeper instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Boss phases run
	var boss_script = load("res://scripts/bosses/orchard_keeper.gd")
	_check(boss_script != null and boss_script.can_instantiate(), "orchard keeper script loads")
	if boss_script != null:
		var b = boss_script.new()
		_check(b != null, "orchard keeper script instantiates")
		if b != null:
			for p in [1, 2, 3]:
				b.run_phase(p)
				_check(b.phase == p, "phase %d active" % p)
				_check(b.lantern_drain >= 0.0, "lantern drain present phase %d" % p)
			_check(b.unique_drop == "orchard_heart", "unique drop orchard_heart")
			_check(b.music_cue == "boss", "music cue from existing boss track")
			b.run_pattern("root_slam")
			_check(b.is_staggered and b.stagger_timer > 0.0, "stagger window opens")
			b.free()

	# Quest data
	var qm = get_node("/root/QuestManager")
	var new_quests := ["side_orchard_fruit", "side_orchard_lamps", "side_orchard_cider", "side_orchard_favour"]
	for qid in new_quests:
		_check(qm.quests.has(qid), "quest exists: " + qid)

	# Secrets count
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 57, "secrets count includes 6 new (total %d)" % sm.fragments.size())
	for i in range(52, 58):
		_check(sm.fragments.has("secret_%d" % i), "secret exists: secret_%d" % i)

	# New material
	var inv = get_node("/root/InventoryManager")
	_check(not inv.get_item_data("lanternfruit").is_empty(), "lanternfruit material exists")

	# Enemy scripts
	var bc = load("res://scripts/enemies/briar_crawler.gd")
	_check(bc != null and bc.can_instantiate(), "briar crawler script loads")
	var ow = load("res://scripts/enemies/orchard_wisp.gd")
	_check(ow != null and ow.can_instantiate(), "orchard wisp script loads")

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
				_check(wm.fast_travel_points.size() >= 7, "fast travel points on world map (%d)" % wm.fast_travel_points.size())
				_check(wm.fast_travel_points.has(WorldLayout.FRUITMERE_CENTER), "fruitmere fast travel point on world map")
			_check(winst.get_node_or_null("LanternOrchard") != null, "lantern orchard placed in main world")
			_check(winst.get_node_or_null("Fruitmere") != null, "fruitmere placed in main world")
			winst.queue_free()
			await get_tree().process_frame

	# Save/load round trip with all seven regions unlocked
	var save = get_node("/root/SaveManager")
	var regions := ["Ashfall Reach", "Glass Fen", "Frostfall Shelf", "Drowned Market", "Thunder Steppe", "Sunken Crown Spire", "The Lantern Orchard"]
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
	_check(regions_loaded.size() == 7, "all seven regions unlocked round trip (%d)" % regions_loaded.size())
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
