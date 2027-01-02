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
	var ds = load("res://scenes/dungeons/glaze_hollow.tscn")
	_check(ds != null, "glaze_hollow scene loads")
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
		_check(bn != null and str(bn) == "Ice Warden Sigrun", "boss name Ice Warden Sigrun")
	_check(dinst.rooms is Array and dinst.rooms.size() == 4, "dungeon has 4 rooms")
	if dinst.rooms is Array and dinst.rooms.size() == 4:
		_check(str(dinst.rooms[0]) == "Entrance", "room 0 Entrance")
		_check(str(dinst.rooms[1]) == "FrozenLedges", "room 1 FrozenLedges")
		_check(str(dinst.rooms[2]) == "BlueIceChamber", "room 2 BlueIceChamber")
		_check(str(dinst.rooms[3]) == "ColdShaft", "room 3 ColdShaft")
	dinst.queue_free()
	await get_tree().process_frame

	var boss_script = load("res://scripts/bosses/ice_warden_sigrun.gd")
	_check(boss_script != null and boss_script.can_instantiate(), "boss script loads")
	if boss_script != null:
		var b = boss_script.new()
		add_child(b)
		await get_tree().process_frame
		_check(b != null, "boss instantiates")
		_check(float(b.max_health) > 0.0, "boss has health")
		_check(str(b.unique_drop) == "glaze_heart", "boss unique drop")
		b.take_damage(b.max_health * 0.5)
		_check(int(b.phase) >= 2, "boss reaches phase 2")
		b.take_damage(b.max_health * 0.5)
		_check(int(b.phase) >= 3, "boss reaches phase 3")
		b.run_pattern("ice_shard")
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
	var entries: Array = []
	if parsed is Array:
		for row in parsed:
			if row is Dictionary and str(row.get("dungeon", "")) == "glaze_hollow":
				entries.append(row)
	_check(entries.size() >= 2, "glaze_hollow has >=2 enemies (%d)" % entries.size())
	var has_mole := false
	var has_hound := false
	for row in entries:
		if row is Dictionary:
			if str(row.get("id", "")) == "frost_lynx" and str(row.get("name", "")) == "Frost Lynx":
				has_mole = true
			if str(row.get("id", "")) == "ice_moth" and str(row.get("name", "")) == "Ice Moth":
				has_hound = true
	_check(has_mole, "frost_lynx Frost Lynx present")
	_check(has_hound, "ice_moth Ice Moth present")

	var hf = FileAccess.open("res://data/hazards.json", FileAccess.READ)
	var htxt = hf.get_as_text() if hf != null else ""
	if hf != null:
		hf.close()
	var hparsed = JSON.parse_string(htxt)
	var hfound := false
	var hkind := ""
	if hparsed is Array:
		for row in hparsed:
			if row is Dictionary and str(row.get("dungeon", "")) == "glaze_hollow":
				hfound = true
				hkind = str(row.get("kind", ""))
	_check(hfound, "hazards.json has glaze_hollow entry")
	_check(hkind == "ice", "glaze_hollow hazard kind ice")

	var sm = get_node("/root/SecretManager")
	_check(sm != null, "SecretManager present")
	if sm != null:
		_check(sm.fragments.has("secret_130"), "secret_130 exists")
		_check(sm.fragments.has("secret_135"), "secret_135 exists")
		_check(sm.fragments.size() >= 117, "secrets count >= 135 (%d)" % sm.fragments.size())

	var qf = FileAccess.open("res://data/quests/whitescarp.json", FileAccess.READ)
	var qtxt = qf.get_as_text() if qf != null else ""
	if qf != null:
		qf.close()
	var qparsed = JSON.parse_string(qtxt)
	var has_main := false
	var main_stages := 0
	if qparsed is Dictionary and qparsed.has("quests"):
		for q in qparsed["quests"]:
			if q is Dictionary and str(q.get("title", "")) == "The Ice Warden":
				has_main = true
				var st = q.get("stages", [])
				if st is Array:
					main_stages = st.size()
	_check(has_main, "whitescarp has The Ice Warden quest")
	_check(main_stages == 3, "Ice Warden has 3 stages (%d)" % main_stages)
	if qparsed is Dictionary and qparsed.has("quests"):
		for q in qparsed["quests"]:
			if q is Dictionary and str(q.get("title", "")) == "The Ice Warden":
				var rw = q.get("reward", {})
				_check(rw is Dictionary and str(rw.get("material", "")) == "relic", "Ice Warden reward relic")

	var bsr = FileAccess.open("res://tools/build/doors.gd", FileAccess.READ)
	var bsrc = bsr.get_as_text() if bsr != null else ""
	if bsr != null:
		bsr.close()
	_check(bsrc.find("glaze_hollow.tscn") != -1, "door spec includes glaze_hollow")

	var world = load("res://scenes/world/main_world.tscn")
	_check(world != null, "main world scene loads")
	if world != null:
		var winst = world.instantiate()
		add_child(winst)
		await get_tree().process_frame
		_check(winst.get_node_or_null("GlazeGateDoor") != null, "GlazeGateDoor wired in main world")
		winst.queue_free()
		await get_tree().process_frame

	_finish()

func _finish() -> void:
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)
