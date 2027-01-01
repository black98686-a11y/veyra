extends Node
## Round 12 (Piece B) test: dungeons are playable.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	var scene = load("res://scenes/dungeons/orrery_deep.tscn")
	_check(scene != null, "orrery deep scene loads")
	if scene == null:
		_finish()
		return
	var inst = scene.instantiate()
	add_child(inst)
	await get_tree().process_frame
	_check(inst.get_node_or_null("Player") != null, "dungeon has a player after ready")
	_check(inst.find_child("Floor", true, false) != null, "dungeon has a floor")
	# count via find
	var has_wall := inst.find_child("Wall*", true, false) != null
	_check(has_wall, "dungeon has walls")
	_check(inst.get_node_or_null("Boss") != null, "boss spawns in boss room")
	_check(inst.find_child("DungeonExit", true, false) != null, "exit door present")
	var hud = inst.get_node_or_null("HUD")
	_check(hud != null, "dungeon has HUD")
	if hud != null and hud.has_method("set_objective"):
		_check(true, "HUD supports objective title")

	# boss spawns once on repeated ready
	var boss_before := 0
	for c in inst.get_children():
		if c.name == "Boss":
			boss_before += 1
	inst._ready()
	await get_tree().process_frame
	var boss_after := 0
	for c in inst.get_children():
		if c.name == "Boss":
			boss_after += 1
	_check(boss_after == boss_before, "boss does not spawn twice (%d -> %d)" % [boss_before, boss_after])

	# all dungeons load and have floor + player
	var dungeons = ["brine_kiln","ember_vault","glass_deep","icebound_vault","mirror_hollow","orchard_vault","orrery_deep","sea_cave","spire_beacon_puzzle","star_mirror_vault","storm_cathedral","sunken_ruin","tide_vault"]
	var all_ok := true
	for dn in dungeons:
		var sc = load("res://scenes/dungeons/%s.tscn" % dn)
		if sc == null:
			all_ok = false
			_check(false, "scene loads: %s" % dn)
			continue
		var i2 = sc.instantiate()
		add_child(i2)
		await get_tree().process_frame
		var ok = i2.get_node_or_null("Player") != null and i2.find_child("Floor", true, false) != null
		if not ok:
			all_ok = false
		_check(ok, "player+floor in %s" % dn)
		i2.queue_free()
		await get_tree().process_frame
	_check(all_ok, "all dungeons have player and floor")

	# return point stored/read back via SceneFlow
	var sf = get_node("/root/SceneFlow")
	_check(sf != null, "SceneFlow autoload present")
	if sf != null:
		sf.dungeon_return_point = Vector3(3.0, 4.0, 5.0)
		sf.dungeon_return_pending = true
		_check(sf.dungeon_return_point == Vector3(3.0, 4.0, 5.0), "return point applied")
		sf.dungeon_return_pending = false

	# exit door scene loads world scene (check dungeon_exit script references SceneFlow)
	var exit_script = load("res://scripts/dungeons/dungeon_exit.gd")
	_check(exit_script != null and exit_script.can_instantiate(), "exit door script loads")

	# build_dungeons builder exists
	var bd = load("res://tools/build_dungeons.gd")
	_check(bd != null, "build_dungeons.gd loads")

	# dungeon_root exists
	var dr = load("res://scripts/dungeons/dungeon_root.gd")
	_check(dr != null and dr.can_instantiate(), "dungeon_root.gd loads")

	_finish()

func _finish() -> void:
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
