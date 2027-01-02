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
	var world = load("res://scenes/world/main_world.tscn")
	_check(world != null, "main world scene loads")
	if world != null:
		var winst = world.instantiate()
		_check(winst != null, "main world instantiates")
		if winst != null:
			add_child(winst)
			await get_tree().process_frame
			await get_tree().process_frame
			_check(winst.get_node_or_null("AshGarden") != null, "AshGarden placed in main world")
			_check(winst.get_node_or_null("Emberwell") != null, "Emberwell placed in main world")
			_check(winst.get_node_or_null("SableMoor") != null, "old region SableMoor intact")
			_check(winst.get_node_or_null("AmberReach") != null, "old region AmberReach intact")
			_check(winst.get_node_or_null("Mirrorhold") != null, "old region Mirrorhold intact")
			var village = winst.get_node_or_null("Emberwell")
			if village != null:
				for npc_name in ["BedTenderOsun", "AshGardenerLila", "SeedKeeperFatima", "WaterCarrierReza", "ElderTanvir"]:
					_check(village.get_node_or_null(npc_name) != null, "NPC %s exists" % npc_name)
				var lm = village.get_node_or_null("Landmarks")
				_check(lm != null, "Emberwell Landmarks group exists")
				if lm != null:
					_check(lm.get_child_count() >= 2, "at least 2 landmarks (%d)" % lm.get_child_count())
					_check(lm.get_node_or_null("StoneWateringTrough") != null, "StoneWateringTrough landmark exists")
					_check(lm.get_node_or_null("SmokeVentShrine") != null, "SmokeVentShrine landmark exists")
			var region = winst.get_node_or_null("AshGarden")
			if region != null:
				_check(abs(region.position.x + 200.0) < 1.0 and abs(region.position.z - 200.0) < 1.0, "AshGarden at right centre")
			winst.queue_free()
			await get_tree().process_frame

	var wl = load("res://scripts/world/world_layout.gd")
	if wl != null:
		_check(int(wl.biome_at(-200.0, 200.0)) == 21, "biome at ash garden centre is 21")

	var qf = FileAccess.open("res://data/quests/ashgarden.json", FileAccess.READ)
	var qtxt = qf.get_as_text() if qf != null else ""
	if qf != null:
		qf.close()
	var qparsed = JSON.parse_string(qtxt)
	var quests: Array = []
	if qparsed is Dictionary and qparsed.has("quests"):
		quests = qparsed["quests"]
	_check(quests.size() >= 4, "ash garden has >=4 quests (%d)" % quests.size())
	var ok_stages := true
	for q in quests:
		if q is Dictionary:
			var st = q.get("stages", [])
			if not (st is Array) or st.size() < 3:
				ok_stages = false
	_check(ok_stages and quests.size() >= 4, "all ash garden quests have >=3 stages")

	var df = FileAccess.open("res://data/dialogue/ashgarden.json", FileAccess.READ)
	var dtxt = df.get_as_text() if df != null else ""
	if df != null:
		df.close()
	var dparsed = JSON.parse_string(dtxt)
	var topic_count := 0
	if dparsed is Dictionary:
		topic_count = dparsed.size()
	_check(topic_count >= 5, "ash garden has >=5 dialogue topics (%d)" % topic_count)

	var _iidx_file = FileAccess.open("res://data/items/index.json", FileAccess.READ)
	var _iidx_txt = _iidx_file.get_as_text() if _iidx_file != null else ""
	if _iidx_file != null:
		_iidx_file.close()
	var _iidx_parsed = JSON.parse_string(_iidx_txt)
	var _item_files: Array = _iidx_parsed if _iidx_parsed is Array else []
	var items: Dictionary = {}
	for _ifn in _item_files:
		var _ifile = FileAccess.open("res://data/items/" + str(_ifn), FileAccess.READ)
		var _itxt = _ifile.get_as_text() if _ifile != null else ""
		if _ifile != null:
			_ifile.close()
		var _iparsed = JSON.parse_string(_itxt)
		if _iparsed is Dictionary and _iparsed.has("items"):
			var _part: Dictionary = _iparsed["items"]
			for k in _part.keys():
				items[k] = _part[k]
	_check(items.has("ash_bloom"), "ash_bloom item exists")
	_check(items.has("seed_pouch"), "seed_pouch item exists")

	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)
