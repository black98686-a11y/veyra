extends SceneTree
## Scene generator for Veyra: The Sunken Crown (stage 0).
##
## The .tscn files under scenes/ are real Godot scenes; this script builds them from
## code so every property name is checked by the engine. Re-run after changing layout:
##   godot --headless --path . --import
##   godot --headless --path . --script tools/build_scenes.gd

const PLAYER_PATH := "res://scenes/player/player.tscn"
const WORLD_PATH := "res://scenes/world/main_world.tscn"
const MENU_PATH := "res://scenes/menus/main_menu.tscn"

const KAYKIT_ROGUE := "res://assets/thirdparty/kaykit_adventurers/Characters/gltf/Rogue_Hooded.glb"

const WORLD_SIZE := 240.0
const WATER_LEVEL := 0.12
const BEACON_POS := Vector3(-5.0, 13.0, -28.0)

const BuildScenesLandmarks := preload("res://tools/build_scenes_landmarks.gd")

const BuildScenesRegions := preload("res://tools/build_scenes_regions.gd")


func _initialize() -> void:
	var failures: Array[String] = []
	failures.append_array(BuildScenesLandmarks.build_player())
	failures.append_array(_build_world())
	failures.append_array(_build_menu())
	if failures.is_empty():
		print("[build_scenes] OK: wrote player.tscn, main_world.tscn, main_menu.tscn")
		quit(0)
	else:
		for f in failures:
			printerr("[build_scenes] FAILED: " + f)
		quit(1)


# ------------------------------------------------------------------- world ----

func _build_world() -> Array[String]:
	var failures: Array[String] = []
	var root := Node3D.new()
	root.name = "World"
	root.set_script(load("res://scripts/world/main_world.gd"))

	# World environment + sky.
	var env := WorldEnvironment.new()
	env.name = "WorldEnvironment"
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky.sky_material = sky_mat
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = environment
	root.add_child(env)

	# Sun + moon.
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-45, 30, 0)
	sun.light_color = Color(1, 0.96, 0.88)
	sun.light_energy = 1.2
	root.add_child(sun)

	var moon := DirectionalLight3D.new()
	moon.name = "Moon"
	moon.rotation_degrees = Vector3(-30, -60, 0)
	moon.light_color = Color(0.55, 0.68, 0.98)
	moon.light_energy = 0.3
	moon.visible = false
	root.add_child(moon)

	# Day/night cycle.
	var day_night := Node3D.new()
	day_night.name = "DayNight"
	day_night.set_script(load("res://scripts/world/day_night.gd"))
	day_night.set("sun_path", NodePath("../Sun"))
	day_night.set("moon_path", NodePath("../Moon"))
	day_night.set("environment_path", NodePath("../WorldEnvironment"))
	day_night.set("stars_path", NodePath("../Stars"))
	day_night.set("day_length_seconds", 300.0)
	day_night.set("time_of_day", 16.3)
	day_night.set("auto_advance", true)
	root.add_child(day_night)

	# --- Terrain (chunked streamer) ---
	var terrain := Node3D.new()
	terrain.name = "Terrain"
	terrain.set_script(load("res://scripts/world/terrain_streamer.gd"))
	root.add_child(terrain)

	# --- Sea ---
	var water := MeshInstance3D.new()
	water.name = "Water"
	var plane := PlaneMesh.new()
	plane.size = Vector2(900.0, 900.0)
	water.mesh = plane
	water.position = Vector3(0.0, WATER_LEVEL, 0.0)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var water_mat := ShaderMaterial.new()
	water_mat.shader = load("res://assets/shaders/water.gdshader")
	water.material_override = water_mat
	root.add_child(water)

	# --- Props, village, trail camp ---
	var builder := Node3D.new()
	builder.name = "WorldBuilder"
	builder.set_script(load("res://scripts/world/world_builder.gd"))
	root.add_child(builder)

	# --- Beacons (5 total) ---
	var beacon_positions: Array[Vector3] = [BEACON_POS]
	beacon_positions.append(Vector3(60.0, WorldLayout.height_at(60.0, -60.0) + 0.5, -60.0))
	beacon_positions.append(Vector3(-80.0, WorldLayout.height_at(-80.0, -40.0) + 0.5, -40.0))
	beacon_positions.append(Vector3(70.0, WorldLayout.height_at(70.0, 70.0) + 0.5, 70.0))
	beacon_positions.append(Vector3(-60.0, WorldLayout.height_at(-60.0, 80.0) + 0.5, 80.0))
	for i in beacon_positions.size():
		var b := Node3D.new()
		b.name = "Beacon" if i == 0 else "Beacon%d" % (i + 1)
		b.position = beacon_positions[i]
		b.set_script(load("res://scripts/world/beacon.gd"))
		if i > 0:
			b.set("beacon_name", "Beacon %d" % (i + 1))
		root.add_child(b)

	BuildScenesRegions.build_regions(root)


	# --- Player ---
	if ResourceLoader.exists(PLAYER_PATH):
		var player := (load(PLAYER_PATH) as PackedScene).instantiate() as Node3D
		player.name = "Player"
		player.position = Vector3(10.0, 5.2, 50.0)
		root.add_child(player)
	else:
		failures.append("player.tscn missing while building the world")

	# --- HUD ---
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(load("res://scripts/ui/hud.gd"))
	root.add_child(hud)

	# --- Weather ---
	var weather := Node.new()
	weather.name = "Weather"
	weather.set_script(load("res://scripts/world/weather.gd"))
	root.add_child(weather)

	# --- Stars ---
	var stars := _build_stars()
	stars.name = "Stars"
	root.add_child(stars)

	BuildScenesLandmarks._save_scene(root, WORLD_PATH, failures)
	return failures


func _build_stars() -> MeshInstance3D:
	# The star dome mesh is built at runtime by starfield.gd so the scene file stays small.
	var stars := MeshInstance3D.new()
	stars.name = "Stars"
	stars.set_script(load("res://scripts/world/starfield.gd"))
	return stars


# -------------------------------------------------------------------- menu ----

func _build_menu() -> Array[String]:
	var failures: Array[String] = []
	var root := Control.new()
	root.name = "MainMenu"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_script(load("res://scripts/ui/main_menu.gd"))

	if ResourceLoader.exists(WORLD_PATH):
		var preview := (load(WORLD_PATH) as PackedScene).instantiate() as Node3D
		preview.name = "WorldPreview"
		preview.set("preview_mode", true)
		root.add_child(preview)
	else:
		failures.append("main_world.tscn missing while building the menu")

	BuildScenesLandmarks._save_scene(root, MENU_PATH, failures)
	return failures


# ----------------------------------------------------------------- helpers ----

func _try_set(obj: Object, prop: String, value: Variant) -> void:
	for p in obj.get_property_list():
		if String(p["name"]) == prop:
			obj.set(prop, value)
			return
	failures_note("%s has no property '%s'" % [obj.get_class(), prop])


var _notes: Array[String] = []


func failures_note(text: String) -> void:
	_notes.append(text)
	printerr("[build_scenes] note: " + text)


