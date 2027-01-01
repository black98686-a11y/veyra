extends Node
## Round 11 (Piece D) test.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# Dungeon scene loads
	var dungeon = load("res://scenes/dungeons/orrery_deep.tscn")
	_check(dungeon != null, "orrery deep dungeon scene loads")
	if dungeon != null:
		var inst = dungeon.instantiate()
		_check(inst != null, "orrery deep instantiates")
		if inst != null:
			inst._ready()
			_check(inst.get("rooms").size() >= 4, "orrery deep has 4 rooms")
			_check(inst.get("mirror_beam_hazard") == true, "mirror beam hazard present")
			inst.trigger_mirror_beam()
			inst.shift_beam(1.0)
			_check(inst.get("beams_survived") >= 1, "mirror beam hazard triggers")
			inst.shelter_from_beam()
			_check(inst.get("sheltered") == true, "mirror beam shelter works")
			inst.turn_lens()
			_check(inst.get("lens_turned") == true, "lens turns")
			_check(inst.get("way_open") == true, "lens opens way")
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Boss scene loads
	var boss_scene = load("res://scenes/bosses/starfall_warden.tscn")
	_check(boss_scene != null, "starfall warden boss scene loads")
	if boss_scene != null:
		var inst = boss_scene.instantiate()
		_check(inst != null, "starfall warden instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Boss phases run
	var boss_script = load("res://scripts/bosses/starfall_warden.gd")
	_check(boss_script != null and boss_script.can_instantiate(), "starfall warden script loads")
	if boss_script != null:
		var b = boss_script.new()
		_check(b != null, "starfall warden script instantiates")
		if b != null:
			for p in [1, 2, 3]:
				b.run_phase(p)
				_check(b.phase == p, "phase %d active" % p)
			_check(b.unique_drop == "starfall_core", "unique drop starfall_core")
			_check(b.coin_drop == 300, "drops 300 coins")
			b.run_pattern("mirror_beam")
			_check(b.is_staggered and b.stagger_timer > 0.0, "stagger window opens")
			b.free()

	# Quest data
	var qm = get_node("/root/QuestManager")
	_check(qm.quests.has("main_starfall"), "quest exists: main_starfall")
	if qm.quests.has("main_starfall"):
		var q = qm.quests["main_starfall"]
		_check(q["stages"].size() == 3, "main_starfall has 3 stages")
		_check(q["reward"].get("coins", 0) == 150, "main_starfall reward 150 coins")
		_check(q["reward"].get("material", "") == "relic", "main_starfall reward relic")

	# Secrets count
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 69, "secrets count >= 69 (%d)" % sm.fragments.size())

	# Enemy scripts
	var mw = load("res://scripts/enemies/mirror_wisp.gd")
	_check(mw != null and mw.can_instantiate(), "mirror wisp script loads")
	if mw != null:
		var e = mw.new()
		_check(e.respawn_enabled == true, "mirror wisp respawns")
		_check(e.drop_item == "starfall_glass", "mirror wisp drops starfall_glass")
		e.free()
	var lc = load("res://scripts/enemies/lens_crawler.gd")
	_check(lc != null and lc.can_instantiate(), "lens crawler script loads")
	if lc != null:
		var e2 = lc.new()
		_check(e2.respawn_enabled == true, "lens crawler respawns")
		_check(e2.drop_item == "mirror_shard", "lens crawler drops mirror_shard")
		e2.free()

	# Dialogue for new NPC
	var entry: Dictionary = DialogueManager.dialogue_data.get("elder_nebula", {})
	_check(entry.has("nodes") and entry["nodes"].has("start"), "dialogue present: elder_nebula")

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
