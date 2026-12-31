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
var player: LanternBearer
var day_night: DayNightCycle
var hud: VeyraHud
var world_builder: WorldBuilder

var beacons_lit: int = 0

var _in_range: bool = false
var _preview_camera: Camera3D
var _preview_angle: float = 0.0
var _clock_accum: float = 0.0


func _ready() -> void:
	beacon = get_node_or_null("Beacon") as VeyraBeacon
	player = get_node_or_null("Player") as LanternBearer
	day_night = get_node_or_null("DayNight") as DayNightCycle
	hud = get_node_or_null("HUD") as VeyraHud
	world_builder = get_node_or_null("WorldBuilder") as WorldBuilder
	if preview_mode:
		_setup_preview()
	else:
		_setup_gameplay()


func _exit_tree() -> void:
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# ---------------------------------------------------------------- gameplay ----

func _setup_gameplay() -> void:
	if player != null:
		var spawn: Vector3 = WorldLayout.spawn_point()
		player.global_position = spawn
		player.spawn_position = spawn
		if player.camera_rig != null:
			player.camera_rig.yaw = 0.0
			player.camera_rig.pitch = deg_to_rad(-13.0)
			player.camera_rig._follow(1.0, true)
	if beacon != null:
		beacon.kindled.connect(_on_beacon_kindled)
	if hud != null:
		hud.set_objective("Follow the dirt trail up the hill and kindle Aurel's Lantern, the first of the five lost beacons.")
		hud.set_beacons(0, TOTAL_BEACONS)
		hud.pause_changed.connect(_on_pause_changed)
		if not SceneFlow.are_assets_ready():
			hud.show_toast("Third-party assets are missing. Run scripts/fetch_assets.sh, then restart.", 12.0)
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

	if beacon != null and player != null and hud != null and not hud.is_paused:
		var in_range: bool = not beacon.lit and beacon.is_player_in_range(player.global_position)
		if in_range != _in_range or _in_range:
			_in_range = in_range
			if _in_range:
				hud.set_prompt(_interact_text(beacon.beacon_name), true)
			else:
				hud.set_prompt("", false)


func _unhandled_input(event: InputEvent) -> void:
	if preview_mode or hud == null or hud.is_paused:
		return
	if event.is_action_pressed(&"interact") and _in_range and beacon != null and not beacon.lit:
		get_viewport().set_input_as_handled()
		beacon.kindle()


func _interact_text(beacon_label: String) -> String:
	if GameInput.is_using_gamepad():
		return "[X]  Kindle %s" % beacon_label
	return "[E]  Kindle %s" % beacon_label


func _on_beacon_kindled(kindled_beacon: VeyraBeacon) -> void:
	beacons_lit += 1
	if kindled_beacon == beacon:
		var flame: Vector3 = beacon.flame_position()
		AudioDirector.play_at(&"beacon_before", flame, -2.0, 0.9, 90.0)
		AudioDirector.play_at(&"beacon_hum", flame, 2.0, 0.72, 140.0)
		AudioDirector.play_at(&"beacon_chime", flame, 0.0, 1.0, 140.0)
		_in_range = false
		if hud != null:
			hud.set_beacons(beacons_lit, TOTAL_BEACONS)
			hud.set_prompt("", false)
			hud.set_objective("The First Beacon burns. Its light wakes the road to the four beacons beyond Emberlight Shore.")
			hud.show_toast("Aurel's Lantern is kindled!  The dark recedes.", 5.0)


func _on_pause_changed(paused: bool) -> void:
	if player != null:
		player.input_enabled = not paused
		if player.camera_rig != null:
			player.camera_rig.input_enabled = not paused
			if not paused:
				player.camera_rig.set_capture_mouse(true)


func _update_clock() -> void:
	if hud == null or day_night == null:
		return
	hud.set_clock(day_night.clock_text(), _phase_text(day_night.time_of_day))


func _phase_text(hour: float) -> String:
	if hour >= 5.0 and hour < 8.0:
		return "Dawn"
	if hour >= 8.0 and hour < 12.0:
		return "Morning"
	if hour >= 12.0 and hour < 17.0:
		return "Afternoon"
	if hour >= 17.0 and hour < 20.0:
		return "Dusk"
	return "Night"


# ----------------------------------------------------------------- preview ----

func _setup_preview() -> void:
	if hud != null:
		hud.queue_free()
		hud = null
	if player != null:
		player.queue_free()
		player = null
	if day_night != null:
		day_night.time_of_day = preview_time
		day_night.day_length_seconds = 180.0
		day_night.allow_skip = false
		day_night.auto_advance = true
		day_night._apply()
	if beacon != null:
		beacon.force_lit()
	if day_night != null and world_builder != null:
		world_builder.visible = true

	_preview_camera = Camera3D.new()
	_preview_camera.name = "PreviewCamera"
	_preview_camera.fov = 50.0
	_preview_camera.near = 0.1
	_preview_camera.far = 800.0
	add_child(_preview_camera)
	_preview_camera.make_current()
	_preview_angle = deg_to_rad(preview_cam_angle_deg)
	_update_preview_camera()


func _update_preview_camera() -> void:
	if _preview_camera == null:
		return
	var offset := Vector3(cos(_preview_angle) * preview_cam_distance, preview_cam_height, sin(_preview_angle) * preview_cam_distance)
	_preview_camera.global_position = preview_cam_pivot + offset
	_preview_camera.look_at(preview_cam_pivot + Vector3(0.0, 2.5, 0.0), Vector3.UP)


func fast_travel_to_beacon() -> void:
	if beacon != null and beacon.lit and player != null:
		player.global_position = beacon.flame_position() + Vector3(0.0, -2.0, 0.0)
		player.velocity = Vector3.ZERO
