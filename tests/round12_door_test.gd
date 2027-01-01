extends Node
## Round 12 (Piece A) test: real dungeon doors.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# Door scene loads
	var door_scene = load("res://scenes/world/dungeon_door.tscn")
	_check(door_scene != null, "dungeon_door scene loads")
	if door_scene != null:
		var inst = door_scene.instantiate()
		_check(inst != null, "dungeon_door instantiates")
		if inst != null:
			add_child(inst)
			await get_tree().process_frame
			inst.queue_free()
			await get_tree().process_frame

	# Exit scene loads
	var exit_scene = load("res://scenes/dungeons/dungeon_exit.tscn")
	_check(exit_scene != null, "dungeon_exit scene loads")
	if exit_scene != null:
		var inst2 = exit_scene.instantiate()
		_check(inst2 != null, "dungeon_exit instantiates")
		if inst2 != null:
			add_child(inst2)
			await get_tree().process_frame
			inst2.queue_free()
			await get_tree().process_frame

	# Door script fields
	var door_script = load("res://scripts/world/dungeon_door.gd")
	_check(door_script != null and door_script.can_instantiate(), "dungeon_door script loads")
	if door_script != null:
		var d = door_script.new()
		_check("dungeon_scene" in d, "door has dungeon_scene field")
		_check("door_name" in d, "door has door_name field")
		_check("requires_beacon" in d, "door has requires_beacon field")
		d.free()

	# Exit script loads
	var exit_script = load("res://scripts/dungeons/dungeon_exit.gd")
	_check(exit_script != null and exit_script.can_instantiate(), "dungeon_exit script loads")

	# Every dungeon scene has an exit door
	var dungeons = ["brine_kiln","ember_vault","glass_deep","icebound_vault","mirror_hollow","orchard_vault","orrery_deep","sea_cave","spire_beacon_puzzle","star_mirror_vault","storm_cathedral","sunken_ruin","tide_vault"]
	var all_have_exit := true
	for dn in dungeons:
		var sc = load("res://scenes/dungeons/%s.tscn" % dn)
		if sc == null:
			all_have_exit = false
			_check(false, "dungeon scene loads: %s" % dn)
			continue
		var inst = sc.instantiate()
		var exit_node = null
		if inst != null:
			exit_node = inst.find_child("DungeonExit", true, false)
			inst.queue_free()
		if exit_node == null:
			all_have_exit = false
		_check(exit_node != null, "exit door present in %s" % dn)
	_check(all_have_exit, "all dungeon scenes have an exit door")

	# build_scenes_regions.gd places doors
	var f = FileAccess.open("res://tools/build_scenes_regions.gd", FileAccess.READ)
	var src := ""
	if f != null:
		src = f.get_as_text()
		f.close()
	_check(src.find("dungeon_door.tscn") != -1, "build_scenes_regions uses dungeon_door scene")
	_check(src.find("root.add_child(_door)") != -1, "build_scenes_regions adds door nodes")
	var door_count := 0
	for line in src.split("\n"):
		if "Door\"" in line or "Door'," in line:
			door_count += 1
	# count spec entries by dungeon scene references
	var spec_count := 0
	for line in src.split("\n"):
		if "res://scenes/dungeons/" in line and ".tscn" in line:
			spec_count += 1
	_check(spec_count >= 12, "at least 12 dungeon doors specified (%d)" % spec_count)

	# Return point stored and read back
	var sf = get_node("/root/SceneFlow")
	_check(sf != null, "SceneFlow autoload present")
	if sf != null:
		sf.dungeon_return_point = Vector3(7.0, 8.0, 9.0)
		sf.dungeon_return_pending = true
		sf.dungeon_return_scene = "res://scenes/world/main_world.tscn"
		_check(sf.dungeon_return_point == Vector3(7.0, 8.0, 9.0), "return point stored and read back")
		_check(sf.dungeon_return_pending == true, "return pending flag stored")
		_check(sf.dungeon_return_scene == "res://scenes/world/main_world.tscn", "return scene stored")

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
