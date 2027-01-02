extends Node

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await get_tree().process_frame
	if get_parent() != get_tree().root:
		reparent(get_tree().root)
	await _run()

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)

func _run() -> void:
	# Dungeon scene loads
	var ds = load("res://scenes/dungeons/blackglass_deep.tscn")
	_check(ds != null, "blackglass_deep scene loads")
	if ds == null:
		_finish()
		return
	var dinst = ds.instantiate()
	add_child(dinst)
	await get_tree().process_frame
	_check(dinst.get_node_or_null("Player") != null, "dungeon has player")
	_check(dinst.find_child("Floor", true, false) != null, "dungeon has floor")
	var bodies = dinst.find_children("*", "StaticBody3D", true, false)
	var shape_count := 0
	for b in bodies:
		for sh in b.get_children():
			if sh is CollisionShape3D:
				shape_count += 1
	_check(bodies.size() >= 1 and shape_count >= 5, "dungeon has collision (%d bodies, %d shapes)" % [bodies.size(), shape_count])
	_check(dinst.find_child("Hazard", true, false) != null, "dungeon has hazard 1")
	var haz2 = dinst.find_child("Hazard2", true, false)
	_check(haz2 != null, "dungeon has hazard 2")
	# hazard damage reads from hazards.json
	if haz2 != null:
		_check(float(haz2.damage) > 0.0, "hazard dmg from data")
	var exit_node = dinst.find_child("DungeonExit", true, false)
	_check(exit_node != null, "dungeon has DungeonExit")
	var boss_node = dinst.get_node_or_null("Boss")
	_check(boss_node != null, "dungeon spawns boss")
	if boss_node != null:
		var bn = boss_node.get("boss_name")
		_check(bn != null and str(bn) == "Glass Sovereign", "boss name Glass Sovereign")
	dinst.queue_free()
	await get_tree().process_frame

	# Boss script: 3 phases
	var boss_script = load("res://scripts/bosses/blackglass_deep_boss.gd")
	_check(boss_script != null and boss_script.can_instantiate(), "boss script loads")
	if boss_script != null:
		var b = boss_script.new()
		add_child(b)
		await get_tree().process_frame
		_check(b != null, "boss instantiates")
		_check(float(b.max_health) > 0.0, "boss has health")
		_check(str(b.unique_drop) == "blackglass_crown", "boss unique drop")
		b.take_damage(b.max_health * 0.5)
		_check(int(b.phase) >= 2, "boss reaches phase 2")
		b.take_damage(b.max_health * 0.5)
		_check(int(b.phase) >= 3, "boss reaches phase 3")
		b.run_pattern("glass_shatter")
		_check(b.is_staggered, "boss staggers")
		b.free()

	# Enemies: 2 new entries in enemies.json
	var _idx_file = FileAccess.open("res://data/enemies/index.json", FileAccess.READ)
	var _idx_txt = _idx_file.get_as_text() if _idx_file != null else ""
	if _idx_file != null:
		_idx_file.close()
	var _idx_parsed = JSON.parse_string(_idx_txt)
	var _enemy_files: Array = _idx_parsed if _idx_parsed is Array else []
	var parsed: Array = []
	for _ef in _enemy_files:
		var _efile = FileAccess.open("res://data/enemies/" + str(_ef), FileAccess.READ)
		var _etxt = _efile.get_as_text() if _efile != null else ""
		if _efile != null:
			_efile.close()
		var _eparsed = JSON.parse_string(_etxt)
		if _eparsed is Array:
			parsed.append_array(_eparsed)
	var bg_entries: Array = []
	if parsed is Array:
		for row in parsed:
			if row is Dictionary and str(row.get("dungeon", "")) == "blackglass_deep":
				bg_entries.append(row)
	_check(bg_entries.size() >= 2, "blackglass has >=2 enemies (%d)" % bg_entries.size())

	# hazards.json has blackglass entry
	var hf = FileAccess.open("res://data/hazards.json", FileAccess.READ)
	var htxt = hf.get_as_text() if hf != null else ""
	if hf != null:
		hf.close()
	var hparsed = JSON.parse_string(htxt)
	var hfound := false
	if hparsed is Array:
		for row in hparsed:
			if row is Dictionary and str(row.get("dungeon", "")) == "blackglass_deep":
				hfound = true
	_check(hfound, "hazards.json has blackglass entry")

	# Secrets: 75 total
	var sm = get_node("/root/SecretManager")
	_check(sm != null, "SecretManager present")
	if sm != null:
		_check(sm.fragments.has("secret_70"), "secret_70 exists")
		_check(sm.fragments.has("secret_75"), "secret_75 exists")
		_check(sm.fragments.size() >= 75, "secrets count >= 75 (%d)" % sm.fragments.size())

	# Quest line
	var qf = FileAccess.open("res://data/quests/blackglass.json", FileAccess.READ)
	var qtxt = qf.get_as_text() if qf != null else ""
	if qf != null:
		qf.close()
	var qparsed = JSON.parse_string(qtxt)
	var has_main := false
	if qparsed is Dictionary and qparsed.has("quests"):
		for q in qparsed["quests"]:
			if q is Dictionary and str(q.get("id", "")).begins_with("main_"):
				has_main = true
	_check(has_main, "blackglass has main quest line")

	# Door spec in build_scenes_regions
	var bsr = FileAccess.open("res://tools/build/doors.gd", FileAccess.READ)
	var bsrc = bsr.get_as_text() if bsr != null else ""
	if bsr != null:
		bsr.close()
	_check(bsrc.find("blackglass_deep.tscn") != -1, "door spec includes blackglass")

	_finish()

func _finish() -> void:
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)
