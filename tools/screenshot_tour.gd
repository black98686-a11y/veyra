extends Node
## Renders gameplay screenshots into docs/screenshots/ with a real renderer.
## Needs a display/GPU: on a headless Linux box run it under Xvfb with Mesa (llvmpipe):
##   godot --path . --rendering-driver opengl3 --resolution 1280x720 res://tools/screenshot_tour.tscn
## The tour moves the player, changes the time of day and kindles the beacon.

const WORLD_SCENE: String = "res://scenes/world/main_world.tscn"
const OUT_DIR: String = "res://docs/screenshots"

var world: Node3D
var player: LanternBearer
var beacon: VeyraBeacon
var day_night: DayNightCycle
var hud: VeyraHud
var _saved: Array[String] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	world = (load(WORLD_SCENE) as PackedScene).instantiate() as Node3D
	world.set("preview_mode", false)
	add_child(world)
	await _frames(8)
	player = world.get("player") as LanternBearer
	beacon = world.get("beacon") as VeyraBeacon
	day_night = world.get("day_night") as DayNightCycle
	hud = world.get("hud") as VeyraHud
	if player == null or beacon == null or day_night == null:
		printerr("[tour] world nodes missing")
		get_tree().quit(1)
		return
	day_night.auto_advance = false
	if hud != null:
		hud.hint_label.visible = false

	# 1) Spawn rise in the afternoon, looking north to the beacon hill.
	day_night.time_of_day = 15.4
	day_night._apply()
	await _place_player(WorldLayout.spawn_point(), 0.0, -8.0)
	await _frames(14)
	await _save("01_spawn_emberlight_shore")

	# 2) The village square (fountain, cottages, windmill).
	day_night.time_of_day = 14.0
	day_night._apply()
	await _place_player(Vector3(31.0, WorldLayout.height_at(31.0, 33.0) + 0.05, 33.0), 0.0, -10.0)
	await _frames(14)
	await _save("02_village_square")

	# 3) Beside Aurel's Lantern at dusk, before kindling (prompt visible).
	day_night.time_of_day = 17.6
	day_night._apply()
	await _place_player(Vector3(beacon.global_position.x - 1.6, beacon.global_position.y + 0.05, beacon.global_position.z + 6.0), 12.0, -14.0)
	await _frames(14)
	await _save("03_beacon_dusk_unlit")

	# 4) Kindle the beacon and let night fall.
	await _place_player(Vector3(beacon.global_position.x - 1.2, beacon.global_position.y + 0.05, beacon.global_position.z + 5.6), 10.0, -22.0)
	day_night.time_of_day = 20.8
	day_night._apply()
	await _frames(6)
	beacon.kindle()
	await _frames(46)
	await _save("04_beacon_night_kindled")

	# 5) Wide night view of the burning beacon from the plateau edge.
	player.camera_rig.spring_arm.spring_length = 8.5
	await _place_player(Vector3(beacon.global_position.x + 3.4, beacon.global_position.y + 0.05, beacon.global_position.z + 17.5), 6.0, 10.0)
	await _frames(26)
	await _save("05_beacon_night_wide")

	# 6) Walking the trail below the village at morning.
	player.camera_rig.spring_arm.spring_length = 5.6
	day_night.time_of_day = 9.2
	day_night._apply()
	var trail_x: float = 12.6
	var trail_z: float = 39.0
	await _place_player(Vector3(trail_x, WorldLayout.height_at(trail_x, trail_z) + 0.05, trail_z), 14.0, -9.0)
	Input.action_press(&"move_forward")
	await _frames(16)
	Input.action_release(&"move_forward")
	await _save("06_trail_forest_morning")

	print("[tour] saved %d screenshots to %s" % [_saved.size(), OUT_DIR])
	get_tree().quit(0)


func _place_player(pos: Vector3, yaw_deg: float, pitch_deg: float) -> void:
	player.global_position = pos
	player.velocity = Vector3.ZERO
	player.face_direction(Vector3(-sin(deg_to_rad(yaw_deg)), 0.0, -cos(deg_to_rad(yaw_deg))))
	if player.camera_rig != null:
		player.camera_rig.yaw = deg_to_rad(yaw_deg)
		player.camera_rig.pitch = deg_to_rad(pitch_deg)
		player.camera_rig._follow(1.0, true)
		player.camera_rig._apply_rotation()
	await _frames(4)


func _frames(count: int) -> void:
	for i in count:
		await get_tree().process_frame


func _save(shot_name: String) -> void:
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var path: String = OUT_DIR + "/" + shot_name + ".png"
	var error: int = image.save_png(ProjectSettings.globalize_path(path))
	if error == OK:
		_saved.append(shot_name)
		print("[tour] saved ", path)
	else:
		printerr("[tour] could not save %s (error %d)" % [path, error])
