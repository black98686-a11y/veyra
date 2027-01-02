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
			_check(winst.get_node_or_null("FrostQuarry") != null, "FrostQuarry placed in main world")
			_check(winst.get_node_or_null("Quarryrest") != null, "Quarryrest placed in main world")
			_check(winst.get_node_or_null("RussetWood") != null, "old region RussetWood intact")
			_check(winst.get_node_or_null("Fallhollow") != null, "old region Fallhollow intact")
			_check(winst.get_node_or_null("SableMoor") != null, "old region SableMoor intact")
			var village = winst.get_node_or_null("Quarryrest")
			if village != null:
				for npc_name in ["MasonTorin", "NightWatchVera"]:
					_check(village.get_node_or_null(npc_name) != null, "NPC %s exists" % npc_name)
				var lm = village.get_node_or_null("Landmarks")
				_check(lm != null, "Quarryrest Landmarks group exists")
				if lm != null:
					_check(lm.get_child_count() >= 1, "at least 1 landmark (%d)" % lm.get_child_count())
					_check(lm.get_node_or_null("StoneCrane") != null, "StoneCrane landmark exists")
			var region = winst.get_node_or_null("FrostQuarry")
			if region != null:
				_check(abs(region.position.x - 250.0) < 1.0 and abs(region.position.z + 300.0) < 1.0, "FrostQuarry at right centre")
				_check(region.find_child("Hazard", true, false) != null, "region has hazard")
			winst.queue_free()
			await get_tree().process_frame

	var wl = load("res://scripts/world/world_layout.gd")
	if wl != null:
		_check(int(wl.biome_at(250.0, -300.0)) == 34, "biome at frost quarry centre is 34")

	var qf = FileAccess.open("res://data/quests/frostquarry.json", FileAccess.READ)
	var qtxt = qf.get_as_text() if qf != null else ""
	if qf != null:
		qf.close()
	var qparsed = JSON.parse_string(qtxt)
	var quests: Array = []
	if qparsed is Dictionary and qparsed.has("quests"):
		quests = qparsed["quests"]
	_check(quests.size() >= 4, "frost quarry has >=4 quests (%d)" % quests.size())
	var ok_stages := true
	for q in quests:
		if q is Dictionary:
			var st = q.get("stages", [])
			if not (st is Array) or st.size() < 3:
				ok_stages = false
	_check(ok_stages and quests.size() >= 4, "all frost quarry quests have >=3 stages")

	var df = FileAccess.open("res://data/dialogue/frostquarry.json", FileAccess.READ)
	var dtxt = df.get_as_text() if df != null else ""
	if df != null:
		df.close()
	var dparsed = JSON.parse_string(dtxt)
	var topic_count := 0
	if dparsed is Dictionary:
		topic_count = dparsed.size()
	_check(topic_count >= 5, "frost quarry has >=5 dialogue topics (%d)" % topic_count)

	var ef = FileAccess.open("res://data/enemies/frostquarry.json", FileAccess.READ)
	var etxt = ef.get_as_text() if ef != null else ""
	if ef != null:
		ef.close()
	var eparsed = JSON.parse_string(etxt)
	var enemies: Array = eparsed if eparsed is Array else []
	_check(enemies.size() >= 3, "frost quarry has >=3 enemies (%d)" % enemies.size())

	var sf = FileAccess.open("res://data/secrets_frostquarry.json", FileAccess.READ)
	var stxt = sf.get_as_text() if sf != null else ""
	if sf != null:
		sf.close()
	var sparsed = JSON.parse_string(stxt)
	var frags: Dictionary = {}
	if sparsed is Dictionary and sparsed.has("fragments"):
		frags = sparsed["fragments"]
	_check(frags.size() >= 21, "frost quarry has >=21 secrets (%d)" % frags.size())
	var ok_ids := true
	for i in range(238, 259):
		if not frags.has("secret_%d" % i):
			ok_ids = false
	_check(ok_ids, "secrets 238-258 present")

	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)
