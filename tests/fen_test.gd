extends Node
## Fen test: region, village, dungeon and boss load; quest data, secret count, fast travel points.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# --- Region / village / dungeon / boss scenes load ---
	var region = load("res://scenes/world/glass_fen.tscn")
	_check(region != null, "glass fen region scene loads")
	if region != null:
		var inst = region.instantiate()
		_check(inst != null, "glass fen region instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var village = load("res://scenes/world/reedwater.tscn")
	_check(village != null, "reedwater village scene loads")
	if village != null:
		var inst = village.instantiate()
		_check(inst != null, "reedwater village instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var dungeon = load("res://scenes/dungeons/mirror_hollow.tscn")
	_check(dungeon != null, "mirror hollow dungeon scene loads")
	if dungeon != null:
		var inst = dungeon.instantiate()
		inst._ready()
		_check(inst != null, "mirror hollow instantiates")
		_check(inst.get("rooms").size() >= 4, "mirror hollow has 4 rooms")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	var boss_scene = load("res://scenes/bosses/fen_widow.tscn")
	_check(boss_scene != null, "fen widow boss scene loads")
	if boss_scene != null:
		var inst = boss_scene.instantiate()
		_check(inst != null, "fen widow instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# --- Quest data ---
	var qm = get_node("/root/QuestManager")
	var new_quests := ["main_fen", "side_lily", "side_fen_herb", "side_fen_fish", "side_fen_faction"]
	for qid in new_quests:
		_check(qm.quests.has(qid), "quest exists: " + qid)

	# --- Secrets count ---
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 17, "secrets count includes 6 new (total %d)" % sm.fragments.size())

	# --- Enemy scripts ---
	var fs = load("res://scripts/enemies/fen_stalker.gd")
	_check(fs != null and fs.can_instantiate(), "fen stalker script loads")
	var ml = load("res://scripts/enemies/mist_lurker.gd")
	_check(ml != null and ml.can_instantiate(), "mist lurker script loads")

	# --- Fast travel points show on world map ---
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
				_check(wm.fast_travel_points.size() >= 2, "both new fast travel points on world map (%d)" % wm.fast_travel_points.size())
			winst.queue_free()
			await get_tree().process_frame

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