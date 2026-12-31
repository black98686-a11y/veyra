extends Node
## Headless smoke test for stage 0. Run with:
##   godot --headless --path . res://tests/smoke_test.tscn
## Exits with code 0 when every check passes, 1 otherwise.

const MENU_SCENE := "res://scenes/menus/main_menu.tscn"
const WORLD_SCENE := "res://scenes/world/main_world.tscn"

var _failures: Array[String] = []
var _passed: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _check(condition: bool, description: String, detail: String = "") -> void:
	if condition:
		_passed += 1
		print("PASS  %s%s" % [description, ("  [" + detail + "]") if detail != "" else ""])
	else:
		_failures.append(description + (("  [" + detail + "]") if detail != "" else ""))
		print("FAIL  %s%s" % [description, ("  [" + detail + "]") if detail != "" else ""])


func _wait_frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _wait_physics(count: int) -> void:
	for i in count:
		await get_tree().physics_frame


func _press_action(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)


func _release_action(action: StringName) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = false
	Input.parse_input_event(event)


func _run() -> void:
	print("=== Veyra smoke test ===")
	print("Godot ", Engine.get_version_info().get("string", "?"), " | renderer: ", ProjectSettings.get_setting("rendering/renderer/rendering_method", "?"))

	# --- 1. Project basics ---
	_check(FileAccess.file_exists("res://project.godot"), "project.godot exists")
	_check(SceneFlow.are_assets_ready(), "third-party assets are fetched")
	_check(InputMap.has_action(&"move_forward") and InputMap.has_action(&"jump") and InputMap.has_action(&"interact") and InputMap.has_action(&"pause"), "input actions are registered")
	var forward_events := InputMap.action_get_events(&"move_forward")
	_check(forward_events.size() >= 3, "move_forward has keyboard + gamepad bindings", "%d events" % forward_events.size())
	var jump_events := InputMap.action_get_events(&"jump")
	var has_pad_jump := false
	for e in jump_events:
		if e is InputEventJoypadButton:
			has_pad_jump = true
	_check(has_pad_jump, "jump is bound to a gamepad button")

	# --- 2. Main menu scene ---
	var menu_packed := load(MENU_SCENE) as PackedScene
	_check(menu_packed != null, "main_menu.tscn loads")
	if menu_packed != null:
		var menu := menu_packed.instantiate()
		add_child(menu)
		await _wait_frames(6)
		var preview := menu.get_node_or_null("WorldPreview")
		_check(preview != null, "menu has the 3D world preview backdrop")
		var labels := _collect_texts(menu, "Label")
		_check(labels.has("VEYRA"), "menu shows the title VEYRA")
		_check(labels.has("T H E   S U N K E N   C R O W N"), "menu shows the subtitle")
		var buttons := _collect_texts(menu, "Button")
		_check(buttons.has("Begin Journey") and buttons.has("Settings") and buttons.has("How to play") and buttons.has("Quit"), "menu has Begin / Settings / How to play / Quit", ", ".join(buttons))
		var menu_script := menu as Control
		_check(menu_script.get("_settings_panel") != null and menu_script.get("_howto_panel") != null, "settings and how-to-play panels exist")
		# Open + close both panels to exercise their code paths.
		(menu_script.get("_howto_panel") as VeyraHowToPlayPanel).open()
		await _wait_frames(2)
		_check((menu_script.get("_howto_panel") as VeyraHowToPlayPanel).visible, "how to play panel opens")
		(menu_script.get("_howto_panel") as VeyraHowToPlayPanel).close()
		(menu_script.get("_settings_panel") as VeyraSettingsPanel).open()
		await _wait_frames(2)
		_check((menu_script.get("_settings_panel") as VeyraSettingsPanel).visible, "settings panel opens")
		(menu_script.get("_settings_panel") as VeyraSettingsPanel).close()
		await _wait_frames(2)
		menu.queue_free()
		await _wait_frames(3)

	# --- 3. Playable world scene ---
	var world_packed := load(WORLD_SCENE) as PackedScene
	_check(world_packed != null, "main_world.tscn loads")
	if world_packed == null:
		_finish()
		return
	var world := world_packed.instantiate() as Node3D
	world.set("preview_mode", false)
	add_child(world)
	await _wait_frames(4)
	await _wait_physics(30)

	var beacon := world.get_node_or_null("Beacon")
	_check(beacon != null and beacon is VeyraBeacon, "beacon node exists")
	var player := world.get_node_or_null("Player") as LanternBearer
	_check(player != null, "player (lantern-bearer) exists")
	var builder := world.get_node_or_null("WorldBuilder") as WorldBuilder
	_check(builder != null and int(builder.stats.get("trees", 0)) >= 250, "forest is populated", "trees=%s rocks=%s plants=%s" % [builder.stats.get("trees", 0), builder.stats.get("rocks", 0), builder.stats.get("plants", 0)])
	var terrain := world.get_node_or_null("Terrain") as VeyraTerrain
	_check(terrain != null and terrain.build_milliseconds >= 0 and terrain.get_node_or_null("TerrainMesh") != null, "terrain mesh built", "%d ms" % (terrain.build_milliseconds if terrain != null else -1))
	_check(terrain != null and terrain.get_node_or_null("TerrainCollision") != null, "terrain collision exists")
	var day_night := world.get_node_or_null("DayNight") as DayNightCycle
	_check(day_night != null and day_night.sun != null and day_night.moon != null and day_night.env != null, "day/night controller is wired to sun, moon, environment")
	var hud := world.get_node_or_null("HUD") as VeyraHud
	_check(hud != null, "HUD exists")
	var camera_rig := player.camera_rig if player != null else null
	_check(camera_rig != null and camera_rig.camera != null and camera_rig.camera.current, "third-person camera is active")

	if player == null or beacon == null or hud == null or day_night == null or camera_rig == null:
		world.queue_free()
		_finish()
		return

	# Player stands on the terrain at the spawn rise.
	_check(player.is_on_floor(), "player rests on the terrain", "y=%.2f" % player.global_position.y)
	var expected_y: float = WorldLayout.spawn_point().y
	_check(absf(player.global_position.y - expected_y) < 1.2, "player spawns at the spawn rise", "y=%.2f expected~%.2f" % [player.global_position.y, expected_y])
	_check(player.anim != null, "character animation player found", "anim=%s" % str(player._current_anim))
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
	var anim_after_move: String = player._current_anim
	_check(anim_after_move == "Walking_A" or anim_after_move == "Running_A" or anim_after_move == "Idle", "walk animation state is valid", anim_after_move)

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
	await _wait_physics(30)
	var walk_distance: float = (player.global_position - start_pos).length()
	start_pos = player.global_position
	Input.action_press(&"sprint")
	await _wait_physics(30)
	var sprint_distance: float = (player.global_position - start_pos).length()
	Input.action_release(&"sprint")
	Input.action_release(&"move_forward")
	await _wait_physics(20)
	_check(sprint_distance > walk_distance * 1.15, "sprint is faster than walking", "walk=%.2f sprint=%.2f" % [walk_distance, sprint_distance])

	# Camera look: changing yaw rotates the movement basis.
	camera_rig.yaw = deg_to_rad(90.0)
	await _wait_frames(2)
	start_pos = player.global_position
	Input.action_press(&"move_forward")
	await _wait_physics(35)
	Input.action_release(&"move_forward")
	await _wait_physics(3)
	moved = player.global_position - start_pos
	_check(moved.x < -0.8, "camera yaw turns 'forward' with the view", "dx=%.2f dz=%.2f" % [moved.x, moved.z])
	camera_rig.yaw = 0.0

	# Jump.
	await _wait_physics(10)
	var ground_y: float = player.global_position.y
	Input.action_press(&"jump")
	await _wait_physics(2)
	Input.action_release(&"jump")
	var peak_y: float = ground_y
	for i in 14:
		await _wait_physics(1)
		peak_y = maxf(peak_y, player.global_position.y)
	_check(peak_y - ground_y > 0.5, "Space jumps", "rise %.2f m" % (peak_y - ground_y))
	await _wait_physics(60)
	_check(player.is_on_floor(), "player lands again", "y=%.2f" % player.global_position.y)

	# Camera spring arm + FOV.
	_check(camera_rig.spring_arm != null and camera_rig.spring_arm.spring_length > 3.0, "spring arm camera is configured", "length=%.1f" % camera_rig.spring_arm.spring_length)

	# Beacon interaction: walk the player to the plateau, then press interact.
	player.global_position = beacon.global_position + Vector3(0.0, 0.6, 4.6)
	player.velocity = Vector3.ZERO
	if camera_rig != null:
		camera_rig._follow(1.0, true)
	await _wait_physics(30)
	_check(beacon.is_player_in_range(player.global_position), "player is in range of the beacon")
	_check(hud.prompt_panel.visible, "interaction prompt shows near the beacon", hud.prompt_label.text)
	_check(not beacon.lit, "beacon starts unlit")
	_press_action(&"interact")
	await _wait_frames(2)
	_release_action(&"interact")
	await _wait_frames(2)
	_check(beacon.lit, "pressing interact kindles the beacon")
	_check(int(world.get("beacons_lit")) == 1, "world counts one restored beacon")
	_check(hud.beacons_label.text.contains("1 / 5"), "HUD beacon counter updates", hud.beacons_label.text)
	await _wait_frames(90)
	_check(beacon.glow > 0.4, "beacon light rises", "glow=%.2f" % beacon.glow)
	_check(beacon._light.visible and beacon._light.light_energy > 0.5, "beacon light is on", "energy=%.2f" % beacon._light.light_energy)
	_check(beacon._flame.emitting, "beacon flame particles emit")
	_check(not hud.prompt_panel.visible, "prompt hides after kindling")
	for i in 900:
		await _wait_frames(1)
		if beacon.glow > 0.95 and beacon._pillar.visible:
			break
	_check(beacon.glow > 0.95 and beacon._pillar.visible, "sky beam switches on", "glow=%.2f" % beacon.glow)

	# Day/night cycle.
	day_night.auto_advance = false
	day_night.time_of_day = 12.0
	day_night._apply()
	await _wait_frames(1)
	var noon_energy: float = day_night.sun.light_energy
	var noon_top: Color = day_night.sky_mat.sky_top_color
	_check(day_night.sun.visible and noon_energy > 1.0, "noon sun is on", "energy=%.2f" % noon_energy)
	_check(day_night.night_factor < 0.05, "noon is daylight", "night=%.2f" % day_night.night_factor)
	day_night.advance_hours(9.0)  # 21:00
	await _wait_frames(1)
	_check(not day_night.sun.visible and day_night.moon.visible and day_night.moon.light_energy > 0.1, "night swaps sun for moon", "moon=%.2f" % day_night.moon.light_energy)
	_check(day_night.night_factor > 0.8, "night factor is high at 21:00", "night=%.2f" % day_night.night_factor)
	_check(noon_top != day_night.sky_mat.sky_top_color, "sky colour changes with the time of day")
	_check(float(day_night.stars_material.get_shader_parameter("star_opacity")) > 0.5, "stars fade in at night")
	day_night.time_of_day = 10.0
	day_night.auto_advance = true
	day_night._apply()

	# Pause menu.
	hud.set_paused(true)
	await _wait_frames(2)
	_check(get_tree().paused and hud.pause_menu.visible, "pause menu opens and pauses the tree")
	_check(not player.input_enabled, "player input is disabled while paused")
	hud.set_paused(false)
	await _wait_frames(2)
	_check(not get_tree().paused and not hud.pause_menu.visible and player.input_enabled, "resume restores gameplay")

	# Settings persist.
	GameSettings.mouse_sensitivity = 0.003
	GameSettings.commit()
	_check(FileAccess.file_exists(GameSettings.SETTINGS_PATH), "settings are saved to user://settings.cfg")
	GameSettings.reset_to_defaults()

	world.queue_free()
	await _wait_frames(3)
	_finish()


func _finish() -> void:
	print("=== %d passed, %d failed ===" % [_passed, _failures.size()])
	for f in _failures:
		print("  FAILED: ", f)
	await _wait_frames(1)
	get_tree().quit(0 if _failures.is_empty() else 1)


func _collect_texts(root: Node, type_name: String) -> Array[String]:
	var out: Array[String] = []
	var stack: Array[Node] = [root]
	while not stack.is_empty():
		var node: Node = stack.pop_back()
		if node.is_class(type_name):
			if type_name == "Label" and node is Label:
				out.append((node as Label).text)
			elif type_name == "Button" and node is Button:
				out.append((node as Button).text)
		for child in node.get_children():
			stack.append(child)
	return out
