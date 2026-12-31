extends Node
## Round 6 test: region, beacon puzzle, boss, quest data, secret count, enemy scripts, save/load round trip.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	var region = load("res://scenes/world/sunken_crown_spire.tscn")
	_check(region != null, "sunken crown spire region scene loads")
	if region != null:
		var inst = region.instantiate()
		_check(inst != null, "sunken crown spire region instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var puzzle = load("res://scenes/dungeons/spire_beacon_puzzle.tscn")
	_check(puzzle != null, "spire beacon puzzle scene loads")
	if puzzle != null:
		var inst = puzzle.instantiate()
		inst._ready()
		_check(inst != null, "spire beacon puzzle instantiates")
		_check(inst.get("rooms").size() >= 4, "spire beacon puzzle has 4 rooms")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var boss_scene = load("res://scenes/bosses/spire_crown_warden.tscn")
	_check(boss_scene != null, "spire crown warden boss scene loads")
	if boss_scene != null:
		var inst = boss_scene.instantiate()
		_check(inst != null, "spire crown warden instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var boss_script = load("res://scripts/bosses/spire_crown_warden.gd")
	if boss_script != null:
		var b = boss_script.new()
		_check(b != null, "spire crown warden script instantiates")
		if b != null:
			for p in [1, 2, 3, 4]:
				b.run_phase(p)
				_check(b.phase == p, "phase %d active" % p)
			_check(b.lantern_drain >= 0.0, "lantern drain present")

	var qm = get_node("/root/QuestManager")
	var new_quests := ["side_spire_beacon", "side_spire_tide", "side_spire_glass", "side_spire_camp"]
	for qid in new_quests:
		_check(qm.quests.has(qid), "quest exists: " + qid)

	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 41, "secrets count includes 6 new (total %d)" % sm.fragments.size())

	var sc = load("res://scripts/enemies/spire_crawler.gd")
	_check(sc != null and sc.can_instantiate(), "spire crawler script loads")
	var sw = load("res://scripts/enemies/spire_wisp.gd")
	_check(sw != null and sw.can_instantiate(), "spire wisp script loads")

	var save = get_node("/root/SaveManager")
	var data := {
		"player": {"position": [1.0, 2.0, 3.0], "health": 50.0},
		"quest": qm.save_data(),
		"unlocked_regions": ["Ashfall Reach", "Glass Fen", "Frostfall Shelf", "Drowned Market", "Thunder Steppe", "Sunken Crown Spire"],
	}
	var saved_ok = save.save_slot(1, data)
	_check(saved_ok, "save slot ok")
	var loaded = save.load_slot(1)
	_check(not loaded.is_empty(), "load slot ok")
	var regions_loaded: Array = loaded.get("unlocked_regions", [])
	_check(regions_loaded.size() == 6, "all six regions unlocked round trip (%d)" % regions_loaded.size())
	for r in ["Ashfall Reach", "Glass Fen", "Frostfall Shelf", "Drowned Market", "Thunder Steppe", "Sunken Crown Spire"]:
		_check(regions_loaded.has(r), "region recorded: " + r)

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