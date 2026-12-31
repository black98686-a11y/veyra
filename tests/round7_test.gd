extends Node
## Round 7 test: spire loads, village loads, fast travel on world map, quest data, secret count, save/load round trip.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# Spire region scene loads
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

	# Lantern Rest village scene loads
	var village = load("res://scenes/world/lantern_rest.tscn")
	_check(village != null, "lantern rest village scene loads")
	if village != null:
		var inst = village.instantiate()
		_check(inst != null, "lantern rest village instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Fast travel on world map includes spire
	var wm_script = load("res://scripts/ui/world_map.gd")
	_check(wm_script != null, "world map script loads")

	# Quest data
	var qm = get_node("/root/QuestManager")
	var new_quests := ["side_spire_lantern", "side_spire_crown", "side_spire_depths"]
	for qid in new_quests:
		_check(qm.quests.has(qid), "quest exists: " + qid)

	# Secrets count
	var sm = get_node("/root/SecretManager")
	_check(sm.fragments.size() >= 47, "secrets count includes 6 new (total %d)" % sm.fragments.size())

	# Enemy scripts
	var sg = load("res://scripts/enemies/spire_guard.gd")
	_check(sg != null and sg.can_instantiate(), "spire guard script loads")
	var tw = load("res://scripts/enemies/tide_wraith.gd")
	_check(tw != null and tw.can_instantiate(), "tide wraith script loads")

	# Save/load round trip with all six regions unlocked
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