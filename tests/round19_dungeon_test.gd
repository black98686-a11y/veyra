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
	var ds = load("res://scenes/dungeons/reedwater_sink.tscn")
	_check(ds != null, "reedwater_sink scene loads")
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
	if haz2 != null:
		_check(float(haz2.damage) > 0.0, "hazard dmg from data")
	var exit_node = dinst.find_child("DungeonExit", true, false)
	_check(exit_node != null, "dungeon has DungeonExit")
	var boss_node = dinst.get_node_or_null("Boss")
	_check(boss_node != null, "dungeon spawns boss")
	if boss_node != null:
		var bn = boss_node.get("boss_name")
		_check(bn != null and str(bn) == "Marsh Caller Sumi", "boss name Marsh Caller Sumi")
	_check(dinst.rooms is Array and dinst.rooms.size() == 4, "dungeon has 4 rooms")
	if dinst.rooms is Array and dinst.rooms.size() == 4:
		_check(str(dinst.rooms[0]) == "Entrance", "room 0 Entrance")
		_check(str(dinst.rooms[1]) == "MudHall", "room 1 MudHall")
		_check(str(dinst.rooms[2]) == "ShrineChamber", "room 2 ShrineChamber")
		_check(str(dinst.rooms[3]) == "BossRoom", "room 3 BossRoom")
	dinst.queue_free()
	await get_tree().process_frame

	var boss_script = load("res://scripts/bosses/reedwater_sink_boss.gd")
	_check(boss_script != null and boss_script.can_instantiate(), "boss script loads")
	if boss_script != null:
		var b = boss_script.new()
		add_child(b)
		await get_tree().process_frame
		_check(b != null, "boss instantiates")
		_check(float(b.max_health) > 0.0, "boss has health")
		_check(str(b.unique_drop) == "sink_heart", "boss unique drop")
		b.take_damage(b.max_health * 0.5)
		_check(int(b.phase) >= 2, "boss reaches phase 2")
		b.take_damage(b.max_health * 0.5)
		_check(int(b.phase) >= 3, "boss reaches phase 3")
		b.run_pattern("echo_call")
		_check(b.is_staggered, "boss staggers")
		b.free()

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
	var rs_entries: Array = []
	if parsed is Array:
		for row in parsed:
			if row is Dictionary and str(row.get("dungeon", "")) == "reedwater_sink":
				rs_entries.append(row)
	_check(rs_entries.size() >= 2, "reedwater_sink has >=2 enemies (%d)" % rs_entries.size())
	var has_heron := false
	var has_eel := false
	for row in rs_entries:
		if row is Dictionary:
			if str(row.get("id", "")) == "mist_heron" and str(row.get("name", "")) == "Mist Heron":
				has_heron = true
			if str(row.get("id", "")) == "sink_eel" and str(row.get("name", "")) == "Sink Eel":
				has_eel = true
	_check(has_heron, "mist_heron Mist Heron present")
	_check(has_eel, "sink_eel Sink Eel present")

	var hf = FileAccess.open("res://data/hazards.json", FileAccess.READ)
	var htxt = hf.get_as_text() if hf != null else ""
	if hf != null:
		hf.close()
	var hparsed = JSON.parse_string(htxt)
	var hfound := false
	var hkind := ""
	if hparsed is Array:
		for row in hparsed:
			if row is Dictionary and str(row.get("dungeon", "")) == "reedwater_sink":
				hfound = true
				hkind = str(row.get("kind", ""))
	_check(hfound, "hazards.json has reedwater_sink entry")
	_check(hkind == "mud", "reedwater_sink hazard kind mud")

	var sm = get_node("/root/SecretManager")
	_check(sm != null, "SecretManager present")
	if sm != null:
		_check(sm.fragments.has("secret_100"), "secret_100 exists")
		_check(sm.fragments.has("secret_105"), "secret_105 exists")
		_check(sm.fragments.size() >= 105, "secrets count >= 105 (%d)" % sm.fragments.size())

	var qf = FileAccess.open("res://data/quests/marsh.json", FileAccess.READ)
	var qtxt = qf.get_as_text() if qf != null else ""
	if qf != null:
		qf.close()
	var qparsed = JSON.parse_string(qtxt)
	var has_main := false
	var main_stages := 0
	if qparsed is Dictionary and qparsed.has("quests"):
		for q in qparsed["quests"]:
			if q is Dictionary and str(q.get("title", "")) == "The Marsh Caller":
				has_main = true
				var st = q.get("stages", [])
				if st is Array:
					main_stages = st.size()
	_check(has_main, "marsh has The Marsh Caller quest")
	_check(main_stages == 3, "Marsh Caller has 3 stages (%d)" % main_stages)
	if qparsed is Dictionary and qparsed.has("quests"):
		for q in qparsed["quests"]:
			if q is Dictionary and str(q.get("title", "")) == "The Marsh Caller":
				var rw = q.get("reward", {})
				_check(rw is Dictionary and str(rw.get("material", "")) == "relic", "Marsh Caller reward relic")

	var bsr = FileAccess.open("res://tools/build/doors.gd", FileAccess.READ)
	var bsrc = bsr.get_as_text() if bsr != null else ""
	if bsr != null:
		bsr.close()
	_check(bsrc.find("reedwater_sink.tscn") != -1, "door spec includes reedwater_sink")

	var world = load("res://scenes/world/main_world.tscn")
	_check(world != null, "main world scene loads")
	if world != null:
		var winst = world.instantiate()
		add_child(winst)
		await get_tree().process_frame
		_check(winst.get_node_or_null("SinkGateDoor") != null, "SinkGateDoor wired in main world")
		winst.queue_free()
		await get_tree().process_frame

	_finish()

func _finish() -> void:
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)