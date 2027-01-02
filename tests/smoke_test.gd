extends Node
## Smoke test for Veyra. Runs headless and exits with 0 on success, non-zero on failure.

var _failures: int = 0
var _passes: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()


func _run() -> void:
	# --- Autoloads ---
	_check(GameInput != null, "GameInput autoload present")
	_check(GameSettings != null, "GameSettings autoload present")
	_check(AudioDirector != null, "AudioDirector autoload present")
	_check(SceneFlow != null, "SceneFlow autoload present")

	# --- Input map ---
	_check(InputMap.has_action(&"move_forward"), "input action move_forward exists")
	_check(InputMap.has_action(&"move_back"), "input action move_back exists")
	_check(InputMap.has_action(&"move_left"), "input action move_left exists")
	_check(InputMap.has_action(&"move_right"), "input action move_right exists")
	_check(InputMap.has_action(&"jump"), "input action jump exists")
	_check(InputMap.has_action(&"sprint"), "input action sprint exists")
	_check(InputMap.has_action(&"interact"), "input action interact exists")
	_check(InputMap.has_action(&"dodge"), "input action dodge exists")
	_check(InputMap.has_action(&"pause"), "input action pause exists")

	# --- Menu scene ---
	var menu_packed := load("res://scenes/menus/main_menu.tscn") as PackedScene
	_check(menu_packed != null, "main menu scene loads")
	var menu_inst := menu_packed.instantiate() if menu_packed != null else null
	_check(menu_inst != null, "main menu instantiates")
	if menu_inst != null:
		add_child(menu_inst)
		await get_tree().process_frame
		await get_tree().process_frame
		menu_inst.queue_free()
		await get_tree().process_frame

	# --- World scene ---
	var world_packed := load("res://scenes/world/main_world.tscn") as PackedScene
	_check(world_packed != null, "world scene loads")
	var world := world_packed.instantiate() if world_packed != null else null
	_check(world != null, "world instantiates")
	if world != null:
		add_child(world)
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		await get_tree().process_frame
		var terrain := world.get_node_or_null("Terrain")
		_check(terrain != null, "world has Terrain node")
		var player := world.get_node_or_null("Player") as LanternBearer
		_check(player != null, "world has Player (LanternBearer)")
		if player != null:
			# Player stands on the terrain at the spawn rise.
			_check(player.is_on_floor(), "player rests on the terrain", "y=%.2f" % player.global_position.y)
			var expected_y: float = WorldLayout.spawn_point().y
			_check(absf(player.global_position.y - expected_y) < 1.2, "player spawns at the spawn rise", "y=%.2f expected~%.2f" % [player.global_position.y, expected_y])
			_check(player.anim != null, "character animation player found", "anim=%s" % str(player._current_state))
			_check(player.lantern_light != null, "lantern light exists")

			# Movement: forward (W) moves the player north (-Z) in camera space.
			var start_pos: Vector3 = player.global_position
			Input.action_press(&"move_forward")
			await _wait_physics(55)
			Input.action_release(&"move_forward")
			await _wait_physics(4)
			var moved: Vector3 = player.global_position - start_pos
			_check(moved.length() > 1.5, "WASD forward moves the player", "moved %.2f m" % moved.length())
			_check(moved.z < -1.0, "forward movement follows the camera yaw (north)", "dz=%.2f dx=%.2f" % [moved.z, moved.x])
			var anim_after_move: String = player._current_state
			_check(anim_after_move == "Move" or anim_after_move == "Idle", "walk animation state is valid", anim_after_move)

			# Strafe right (D).
			start_pos = player.global_position
			Input.action_press(&"move_right")
			await _wait_physics(40)
			Input.action_release(&"move_right")
			await _wait_physics(3)
			moved = player.global_position - start_pos
			_check(moved.x > 1.0, "D strafes right", "dx=%.2f" % moved.x)

			# Sprint (Shift + W) is faster than walking.
			start_pos = player.global_position
			Input.action_press(&"move_forward")
			Input.action_press(&"sprint")
			await _wait_physics(30)
			Input.action_release(&"move_forward")
			Input.action_release(&"sprint")
			await _wait_physics(3)
			var sprint_moved: float = (player.global_position - start_pos).length()
			# Walk the same distance for comparison.
			start_pos = player.global_position
			Input.action_press(&"move_forward")
			await _wait_physics(30)
			Input.action_release(&"move_forward")
			await _wait_physics(3)
			var walk_moved: float = (player.global_position - start_pos).length()
			_check(sprint_moved > walk_moved, "sprint is faster than walk", "sprint=%.2f walk=%.2f" % [sprint_moved, walk_moved])

			# Jump.
			var y_before: float = player.global_position.y
			Input.action_press(&"jump")
			await _wait_physics(1)
			Input.action_release(&"jump")
			await _wait_physics(15)
			var y_peak: float = player.global_position.y
			_check(y_peak > y_before + 0.8, "jump raises the player", "dy=%.2f" % (y_peak - y_before))
			# Land.
			await _wait_physics(40)
			_check(player.is_on_floor(), "player lands after jump", "on_floor=%s" % str(player.is_on_floor()))

			# Spring arm and collision.
			_check(player.camera_rig != null, "camera rig exists")
			if player.camera_rig != null:
				var arm_len: float = player.camera_rig.spring_arm.spring_length
				_check(arm_len > 0.5 and arm_len < 6.0, "spring arm length sane", "len=%.2f" % arm_len)

			# Beacon interaction.
			var beacon := world.get_node_or_null("Beacon") as VeyraBeacon
			_check(beacon != null, "world has Beacon")
			if beacon != null:
				var flame_before: float = beacon.glow
				# Teleport player to beacon range.
				player.global_position = beacon.global_position + Vector3(0, 1, 4)
				await _wait_frames(8)
				var in_range: bool = beacon.is_player_in_range(player.global_position)
				_check(in_range, "player in beacon interact range", "dist=%.2f" % player.global_position.distance_to(beacon.global_position))
				# Kindle directly (headless has no real input events).
				beacon.kindle()
				await _wait_frames(15)
				_check(beacon.lit, "beacon can be kindled", "lit=%s" % str(beacon.lit))
				_check(beacon.glow > flame_before, "beacon glow increases after kindle", "before=%.2f after=%.2f" % [flame_before, beacon.glow])
				_check(world.beacons_lit >= 1, "world tracks kindled beacons", "lit=%d" % world.beacons_lit)
				var light := beacon.get_node_or_null("Light") as OmniLight3D
				if light != null:
					_check(light.visible or light.light_energy > 0.0, "beacon light on after kindle")
				var beam := beacon.get_node_or_null("Beam") as MeshInstance3D
				if beam != null:
					_check(beam.visible, "beacon sky beam visible")
				var sparks := beacon.get_node_or_null("Sparks") as GPUParticles3D
				if sparks != null:
					_check(sparks.emitting, "beacon sparks emitting")

			# HUD.
			var hud := world.get_node_or_null("HUD") as VeyraHud
			_check(hud != null, "world has HUD")
			if hud != null:
				_check(hud.beacons_label != null, "HUD has beacons counter")

			# Day/night.
			if world.day_night != null:
				_check(world.day_night.sun != null, "day/night has sun")
				_check(world.day_night.moon != null, "day/night has moon")
				_check(world.day_night.sky_mat != null, "day/night has sky")
				_check(world.day_night.stars_material != null or world.day_night.stars_path != null, "day/night has stars")

			# Pause.
			if hud != null:
				hud.set_paused(true)
				await _wait_frames(4)
				_check(hud.is_paused, "pause toggles on")
				hud.set_paused(false)
				await _wait_frames(4)
				_check(not hud.is_paused, "pause toggles off")

		# Settings.
		var settings := GameSettings
		_check(settings != null, "GameSettings singleton")
		settings.camera_shake = false
		_check(not settings.camera_shake, "settings writes camera_shake")
		settings.camera_shake = true

		world.queue_free()
		await get_tree().process_frame

	# --- Test level ---
	var test_level_packed := load("res://scenes/world/test_level.tscn") as PackedScene
	_check(test_level_packed != null, "test level scene loads")
	if test_level_packed != null:
		var tl := test_level_packed.instantiate()
		_check(tl != null, "test level instantiates")
		if tl != null:
			add_child(tl)
			await get_tree().process_frame
			await get_tree().process_frame
			var tl_player := tl.get_node_or_null("Player") as LanternBearer
			_check(tl_player != null, "test level has player instance")
			tl.queue_free()
			await get_tree().process_frame

	# --- Anim check ---
	var anim_check_packed := load("res://tests/anim_check.tscn") as PackedScene
	_check(anim_check_packed != null, "anim check scene loads")

	# --- Enemy data split ---
	var _eidx_file = FileAccess.open("res://data/enemies/index.json", FileAccess.READ)
	var _eidx_txt = _eidx_file.get_as_text() if _eidx_file != null else ""
	if _eidx_file != null:
		_eidx_file.close()
	var _eidx_parsed = JSON.parse_string(_eidx_txt)
	var _enemy_files: Array = _eidx_parsed if _eidx_parsed is Array else []
	var _enemy_count := 0
	for _ef in _enemy_files:
		var _efile = FileAccess.open("res://data/enemies/" + str(_ef), FileAccess.READ)
		var _etxt = _efile.get_as_text() if _efile != null else ""
		if _efile != null:
			_efile.close()
		var _eparsed = JSON.parse_string(_etxt)
		if _eparsed is Array:
			_enemy_count += _eparsed.size()
	_check(_enemy_count == 58, "enemy count after split is 58 (got %d)" % _enemy_count)

	# --- Item data split ---
	var _iidx_file = FileAccess.open("res://data/items/index.json", FileAccess.READ)
	var _iidx_txt = _iidx_file.get_as_text() if _iidx_file != null else ""
	if _iidx_file != null:
		_iidx_file.close()
	var _iidx_parsed = JSON.parse_string(_iidx_txt)
	var _item_files: Array = _iidx_parsed if _iidx_parsed is Array else []
	var _item_count := 0
	for _ifn in _item_files:
		var _ifile = FileAccess.open("res://data/items/" + str(_ifn), FileAccess.READ)
		var _itxt = _ifile.get_as_text() if _ifile != null else ""
		if _ifile != null:
			_ifile.close()
		var _iparsed = JSON.parse_string(_itxt)
		if _iparsed is Dictionary and _iparsed.has("items"):
			_item_count += (_iparsed["items"] as Dictionary).size()
	_check(_item_count == 38, "item count after split is 38 (got %d)" % _item_count)

	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)


func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label + ("  (%s)" % detail if detail != "" else ""))


func _wait_physics(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame


func _wait_frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame
