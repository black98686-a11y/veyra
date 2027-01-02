extends Node3D
## Emberlight Shore: the stage 0 playable world and the main menu backdrop.
## In gameplay mode it wires the player, the first beacon, the day/night clock and the HUD.
## In preview mode (main menu) it hides the player and HUD and orbits a cinematic camera.

@export var preview_mode: bool = false
@export var preview_time: float = 17.15
@export var preview_cam_pivot: Vector3 = Vector3(12.0, 9.0, -2.0)
@export var preview_cam_distance: float = 66.0
@export var preview_cam_height: float = 24.0
@export var preview_cam_angle_deg: float = 35.0
@export var preview_cam_speed_deg: float = 0.6

const TOTAL_BEACONS: int = 5

var beacon: VeyraBeacon
var beacons: Array = []
var player: LanternBearer
var day_night: DayNightCycle
var hud: VeyraHud
var world_builder: WorldBuilder
var terrain: TerrainStreamer
var weather: WeatherSystem
var world_map: WorldMapPanel
var dialogue_box

var beacons_lit: int = 0

var _in_range: bool = false
var _active_beacon: VeyraBeacon
var _preview_camera: Camera3D
var _preview_angle: float = 0.0
var _clock_accum: float = 0.0


func _ready() -> void:
	_load_world_parts()
	beacon = get_node_or_null("Beacon") as VeyraBeacon
	for child in get_children():
		if child is VeyraBeacon:
			beacons.append(child)
	player = get_node_or_null("Player") as LanternBearer
	day_night = get_node_or_null("DayNight") as DayNightCycle
	hud = get_node_or_null("HUD") as VeyraHud
	world_builder = get_node_or_null("WorldBuilder") as WorldBuilder
	terrain = get_node_or_null("Terrain") as TerrainStreamer
	weather = get_node_or_null("Weather") as WeatherSystem
	if preview_mode:
		_setup_preview()
	else:
		_setup_gameplay()


func _load_world_parts() -> void:
	for p in ["res://scenes/world/parts/part_01.tscn", "res://scenes/world/parts/part_02.tscn", "res://scenes/world/parts/part_03.tscn", "res://scenes/world/parts/part_04.tscn"]:
		var ps = load(p)
		if ps == null:
			continue
		var inst = ps.instantiate()
		for c in inst.get_children():
			inst.remove_child(c)
			add_child(c)
		inst.queue_free()

func _exit_tree() -> void:
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _setup_gameplay() -> void:
	if weather != null:
		weather.weather_changed.connect(_on_weather_changed)
		_on_weather_changed(weather.current_state)
	if player != null:
		if SceneFlow.dungeon_return_pending:
			player.global_position = SceneFlow.dungeon_return_point
			player.spawn_position = SceneFlow.dungeon_return_point
			player.health = SceneFlow.dungeon_return_health
			SceneFlow.dungeon_return_pending = false
		else:
			var spawn: Vector3 = WorldLayout.spawn_point()
			player.global_position = spawn
			player.spawn_position = spawn
		if terrain != null:
			terrain.set_target(player)
		if player.camera_rig != null:
			player.camera_rig.yaw = 0.0
			player.camera_rig.pitch = deg_to_rad(-13.0)
			player.camera_rig._follow(1.0, true)
	for b in beacons:
		if b != null:
			b.kindled.connect(_on_beacon_kindled)
	if beacon != null and not beacons.has(beacon):
		beacons.append(beacon)
	if hud != null:
		hud.set_objective("Follow the dirt trail up the hill and kindle Aurel's Lantern, the first of the five lost beacons.")
		hud.set_beacons(0, TOTAL_BEACONS)
		hud.pause_changed.connect(_on_pause_changed)
		if not SceneFlow.are_assets_ready():
			hud.show_toast("Third-party assets are missing. Run scripts/fetch_assets.sh, then restart.", 12.0)
	dialogue_box = (load("res://scripts/ui/dialogue_box.gd") as Script).new()
	if hud != null:
		hud.add_child(dialogue_box)
	_ensure_region_nodes()
	world_map = WorldMapPanel.new()
	world_map.player = player
	world_map.beacons = beacons
	world_map.villages = [WorldLayout.VILLAGE_CENTER, WorldLayout.VILLAGE2_CENTER, WorldLayout.VILLAGE3_CENTER, WorldLayout.CINDERHOLD_CENTER, WorldLayout.REEDWATER_CENTER, WorldLayout.HEARTHSTONE_CENTER, WorldLayout.SALTGATE_CENTER, WorldLayout.WINDCALL_CENTER, WorldLayout.SPIRE_CENTER, WorldLayout.FRUITMERE_CENTER, WorldLayout.BRINEWATCH_CENTER, WorldLayout.STARFALL_CENTER, WorldLayout.MIRRORHOLD_CENTER]
	world_map.fast_travel_points = [WorldLayout.CINDERHOLD_CENTER, WorldLayout.REEDWATER_CENTER, WorldLayout.HEARTHSTONE_CENTER, WorldLayout.SALTGATE_CENTER, WorldLayout.WINDCALL_CENTER, WorldLayout.SPIRE_CENTER, WorldLayout.FRUITMERE_CENTER, WorldLayout.BRINEWATCH_CENTER, WorldLayout.STARFALL_CENTER, WorldLayout.STARFALL_RISE_CENTER, WorldLayout.BLACKGLASS_COVE_CENTER, WorldLayout.MIRRORHOLD_CENTER]
	world_map.fast_travel_callback = fast_travel_to_beacon
	if hud != null:
		hud.add_child(world_map)
		world_map.position = Vector2(20, 80)
	_update_clock()


func _process(delta: float) -> void:
	if preview_mode:
		_preview_angle = fposmod(_preview_angle + deg_to_rad(preview_cam_speed_deg) * delta, TAU)
		_update_preview_camera()
		return

	_clock_accum += delta
	if _clock_accum >= 0.2:
		_clock_accum = 0.0
		_update_clock()
		if player != null and day_night != null:
			player.set_lantern_for_night(day_night.night_factor)
		if hud != null and player != null and player.camera_rig != null:
			hud.set_compass(player.camera_rig.yaw)

	if player != null and hud != null and not hud.is_paused:
		_active_beacon = null
		for b in beacons:
			if b != null and not b.lit and b.is_player_in_range(player.global_position):
				_active_beacon = b
				break
		var in_range: bool = _active_beacon != null
		if in_range != _in_range or _in_range:
			_in_range = in_range
			if _in_range:
				hud.set_prompt(_interact_text(_active_beacon.beacon_name), true)
			else:
				hud.set_prompt("", false)


func _unhandled_input(event: InputEvent) -> void:
	if preview_mode or hud == null or hud.is_paused:
		return
	if event.is_action_pressed(&"map"):
		if world_map != null:
			if world_map.visible:
				world_map.close()
			else:
				world_map.open()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"interact") and _in_range and _active_beacon != null and not _active_beacon.lit:
		get_viewport().set_input_as_handled()
		_active_beacon.kindle()


func _interact_text(beacon_label: String) -> String:
	if GameInput.is_using_gamepad():
		return "[X]  Kindle %s" % beacon_label
	return "[E]  Kindle %s" % beacon_label


func _on_beacon_kindled(kindled_beacon: VeyraBeacon) -> void:
	beacons_lit += 1
	if player != null:
		player.spawn_position = kindled_beacon.flame_position() + Vector3(0.0, -2.0, 0.0)
	var flame: Vector3 = kindled_beacon.flame_position()
	AudioDirector.play_at(&"beacon_before", flame, -2.0, 0.9, 90.0)
	AudioDirector.play_at(&"beacon_hum", flame, 2.0, 0.72, 140.0)
	AudioDirector.play_at(&"beacon_chime", flame, 0.0, 1.0, 140.0)
	_in_range = false
	if hud != null:
		hud.set_beacons(beacons_lit, TOTAL_BEACONS)
		hud.set_prompt("", false)
	if beacons_lit == 1:
		hud.set_objective("The First Beacon burns. Seek Elder Maren.")
		hud.show_toast("Aurel's Lantern is kindled! The dark recedes.", 5.0)
		DialogueManager.start_dialogue("elder_maren", "start")
	elif beacons_lit == 3:
		hud.set_objective("Three beacons burn. The crown stirs.")
		hud.show_toast("The middle light burns. The crown stirs.", 5.0)
	elif beacons_lit == 5:
		hud.set_objective("All five beacons burn. Stand at the shore at dawn.")
		hud.show_toast("All five beacons burn! The crown rises.", 5.0)
	else:
		hud.set_objective("Kindle the next beacon.")
		hud.show_toast("A beacon is kindled.", 4.0)


func _on_weather_changed(_state: int) -> void:
	if day_night != null and day_night.env != null and weather != null:
		day_night.env.volumetric_fog_density = weather.get_fog_density()


func _on_pause_changed(paused: bool) -> void:
	get_tree().paused = paused
	if not paused and player != null and player.camera_rig != null:
		player.camera_rig.set_capture_mouse(true)


func _update_clock() -> void:
	if day_night == null or hud == null:
		return
	var hour: float = day_night.time_of_day
	var h: int = int(floor(hour)) % 24
	var m: int = int((hour - floor(hour)) * 60.0)
	var text: String = "%02d:%02d" % [h, m]
	var phase: String = ""
	if hour < 5.0 or hour >= 20.0:
		phase = "Night"
	elif hour < 7.0:
		phase = "Dawn"
	elif hour < 17.0:
		phase = "Day"
	else:
		phase = "Dusk"
	hud.set_clock(text, phase)


func fast_travel_to_beacon(target_beacon: VeyraBeacon = null) -> void:
	if target_beacon == null:
		target_beacon = beacon
	if target_beacon != null and target_beacon.lit and player != null:
		player.global_position = target_beacon.flame_position() + Vector3(0.0, -2.0, 0.0)
		player.velocity = Vector3.ZERO


func _ensure_region_nodes() -> void:
	var specs := [
		{"name": "AshfallReach", "script": "res://scripts/world/ashfall_reach.gd", "center": WorldLayout.ASHFALL_CENTER},
		{"name": "Cinderhold", "script": "res://scripts/world/cinderhold.gd", "center": WorldLayout.CINDERHOLD_CENTER},
		{"name": "GlassFen", "script": "res://scripts/world/glass_fen.gd", "center": WorldLayout.GLASSFEN_CENTER},
		{"name": "Reedwater", "script": "res://scripts/world/reedwater.gd", "center": WorldLayout.REEDWATER_CENTER},
		{"name": "FrostfallShelf", "script": "res://scripts/world/frostfall_shelf.gd", "center": WorldLayout.FROSTFALL_CENTER},
		{"name": "Hearthstone", "script": "res://scripts/world/hearthstone.gd", "center": WorldLayout.HEARTHSTONE_CENTER},
		{"name": "DrownedMarket", "script": "res://scripts/world/drowned_market.gd", "center": WorldLayout.DROWNED_CENTER},
		{"name": "Saltgate", "script": "res://scripts/world/saltgate.gd", "center": WorldLayout.SALTGATE_CENTER},
		{"name": "ThunderSteppe", "script": "res://scripts/world/thunder_steppe.gd", "center": WorldLayout.THUNDER_CENTER},
		{"name": "WindcallCamp", "script": "res://scripts/world/windcall_camp.gd", "center": WorldLayout.WINDCALL_CENTER},
		{"name": "SunkenCrownSpire", "script": "res://scripts/world/sunken_crown_spire.gd", "center": WorldLayout.SPIRE_CENTER},
		{"name": "LanternRest", "script": "res://scripts/world/lantern_rest.gd", "center": WorldLayout.SPIRE_CENTER},
		{"name": "LanternOrchard", "script": "res://scripts/world/lantern_orchard.gd", "center": WorldLayout.ORCHARD_CENTER},
		{"name": "Fruitmere", "script": "res://scripts/world/fruitmere.gd", "center": WorldLayout.FRUITMERE_CENTER},
		{"name": "SaltwindTerraces", "script": "res://scripts/world/saltwind_terraces.gd", "center": WorldLayout.TERRACE_CENTER},
		{"name": "Brinewatch", "script": "res://scripts/world/brinewatch.gd", "center": WorldLayout.BRINEWATCH_CENTER},
		{"name": "HollowObservatory", "script": "res://scripts/world/hollow_observatory.gd", "center": WorldLayout.OBSERVATORY_CENTER},
		{"name": "Starfall", "script": "res://scripts/world/starfall.gd", "center": WorldLayout.STARFALL_CENTER},
		{"name": "StarfallRise", "script": "res://scripts/world/starfall_rise.gd", "center": WorldLayout.STARFALL_RISE_CENTER},
		{"name": "BlackglassCoast", "script": "res://scripts/world/blackglass_coast.gd", "center": WorldLayout.BLACKGLASS_COAST_CENTER},
		{"name": "BlackglassCove", "script": "res://scripts/world/blackglass_cove.gd", "center": WorldLayout.BLACKGLASS_COVE_CENTER},
		{"name": "Mirrorhold", "script": "res://scripts/world/mirrorhold.gd", "center": WorldLayout.MIRRORHOLD_CENTER},
		{"name": "WhisperMarsh", "script": "res://scripts/world/whisper_marsh.gd", "center": WorldLayout.WHISPER_MARSH_CENTER},
		{"name": "IronSteps", "script": "res://scripts/world/iron_steps.gd", "center": WorldLayout.IRON_STEPS_CENTER},
		{"name": "Anvilrest", "script": "res://scripts/world/anvilrest.gd", "center": WorldLayout.IRON_STEPS_CENTER},
		{"name": "AshGarden", "script": "res://scripts/world/ash_garden.gd", "center": WorldLayout.ASH_GARDEN_CENTER},
		{"name": "Emberwell", "script": "res://scripts/world/emberwell.gd", "center": WorldLayout.ASH_GARDEN_CENTER},
		{"name": "HollowReef", "script": "res://scripts/world/hollow_reef.gd", "center": WorldLayout.HOLLOW_REEF_CENTER},
		{"name": "Tidemark", "script": "res://scripts/world/tidemark.gd", "center": WorldLayout.HOLLOW_REEF_CENTER},
	]
	for spec in specs:
		if get_node_or_null(spec["name"]) != null:
			continue
		var n := Node3D.new()
		n.name = spec["name"]
		var c: Vector2 = spec["center"]
		n.position = Vector3(c.x, WorldLayout.height_at(c.x, c.y), c.y)
		n.set_script(load(spec["script"]))
		add_child(n)


func _setup_preview() -> void:
	if player != null:
		player.visible = false
		player.process_mode = Node.PROCESS_MODE_DISABLED
	if hud != null:
		hud.visible = false
	_preview_camera = Camera3D.new()
	_preview_camera.fov = 42.0
	_preview_camera.far = 400.0
	add_child(_preview_camera)
	_update_preview_camera()


func _update_preview_camera() -> void:
	if _preview_camera == null:
		return
	var offset := Vector3(cos(_preview_angle) * preview_cam_distance, preview_cam_height, sin(_preview_angle) * preview_cam_distance)
	_preview_camera.global_position = preview_cam_pivot + offset
	_preview_camera.look_at(preview_cam_pivot + Vector3(0.0, 2.5, 0.0), Vector3.UP)
