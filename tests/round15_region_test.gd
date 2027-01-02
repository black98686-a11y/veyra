extends Node

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# Region and village placed in main world
	var world = load("res://scenes/world/main_world.tscn")
	_check(world != null, "main world scene loads")
	if world != null:
		var winst = world.instantiate()
		_check(winst != null, "main world instantiates")
		if winst != null:
			add_child(winst)
			await get_tree().process_frame
			await get_tree().process_frame
			_check(winst.get_node_or_null("AmberReach") != null, "AmberReach placed in main world")
			_check(winst.get_node_or_null("Amberhollow") != null, "Amberhollow placed in main world")
			# old regions still intact
			_check(winst.get_node_or_null("BlackglassCove") != null, "old region BlackglassCove intact")
			_check(winst.get_node_or_null("AshfallReach") != null, "old region AshfallReach intact")
			_check(winst.get_node_or_null("Mirrorhold") != null, "old region Mirrorhold intact")
			# 14 old doors still present
			_check(winst.get_node_or_null("BlackglassDeepDoor") != null, "BlackglassDeepDoor still present")
			var door_count := 0
			for c in winst.get_children():
				if String(c.name).ends_with("Door"):
					door_count += 1
			_check(door_count >= 14, "at least 14 door nodes present (%d)" % door_count)
			# village NPCs
			var village = winst.get_node_or_null("Amberhollow")
			if village != null:
				for npc_name in ["WardenAmber","SmithDust","HerbalistGrass","FarmerReed","ElderReach"]:
					_check(village.get_node_or_null(npc_name) != null, "NPC %s exists" % npc_name)
				var lm = village.get_node_or_null("Landmarks")
				_check(lm != null, "Amberhollow Landmarks group exists")
				if lm != null:
					_check(lm.get_child_count() >= 2, "at least 2 landmarks (%d)" % lm.get_child_count())
			winst.queue_free()
			await get_tree().process_frame

	# 4 quests load with >=2 stages
	var qf = FileAccess.open("res://data/quests/amber.json", FileAccess.READ)
	var qtxt = qf.get_as_text() if qf != null else ""
	if qf != null:
		qf.close()
	var qparsed = JSON.parse_string(qtxt)
	var quests: Array = []
	if qparsed is Dictionary and qparsed.has("quests"):
		quests = qparsed["quests"]
	_check(quests.size() >= 4, "amber has >=4 quests (%d)" % quests.size())
	var ok_stages := true
	for q in quests:
		if q is Dictionary:
			var st = q.get("stages", [])
			if not (st is Array) or st.size() < 2:
				ok_stages = false
	_check(ok_stages and quests.size() >= 4, "all quests have >=2 stages")

	# 5 dialogue topics load
	var df = FileAccess.open("res://data/dialogue/amber.json", FileAccess.READ)
	var dtxt = df.get_as_text() if df != null else ""
	if df != null:
		df.close()
	var dparsed = JSON.parse_string(dtxt)
	var topic_count := 0
	if dparsed is Dictionary:
		topic_count = dparsed.size()
	_check(topic_count >= 5, "amber has >=5 dialogue topics (%d)" % topic_count)

	# 2 items exist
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
	_check(items.has("amber_grass"), "amber_grass item exists")
	_check(items.has("amber_resin"), "amber_resin item exists")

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