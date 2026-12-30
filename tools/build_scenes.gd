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


func _initialize() -> void:
	var failures: Array[String] = []
	failures.append_array(_build_player())
	failures.append_array(_build_world())
	failures.append_array(_build_menu())
	if failures.is_empty():
		print("[build_scenes] OK: wrote player.tscn, main_world.tscn, main_menu.tscn")
		quit(0)
	else:
		for f in failures:
			printerr("[build_scenes] FAILED: " + f)
		quit(1)


# ------------------------------------------------------------------ player ----

func _build_player() -> Array[String]:
	var failures: Array[String] = []
	var root := CharacterBody3D.new()
	root.name = "Player"
	root.set_script(load("res://scripts/player/player.gd"))
	root.motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	root.floor_max_angle = deg_to_rad(48.0)
	root.floor_snap_length = 0.35
	root.collision_layer = 2
	root.collision_mask = 1
	root.set("camera_rig_path", NodePath("CameraRig"))
	root.set("visual_path", NodePath("Visual"))
	root.set("model_path", NodePath("Visual/Model"))
	root.set("lantern_light_path", NodePath("Visual/LanternPivot/LanternRoot/LanternLight"))

	# Collision capsule.
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.34
	capsule.height = 1.15
	var collision := CollisionShape3D.new()
	collision.name = "Collision"
	collision.shape = capsule
	collision.position = Vector3(0.0, 0.58, 0.0)
	root.add_child(collision)

	# Visual root (rotates towards the movement direction).
	var visual := Node3D.new()
	visual.name = "Visual"
	root.add_child(visual)

	# KayKit hooded rogue, scaled to about 1.2 m tall. Rotated so it faces -Z.
	var model: Node3D = null
	if ResourceLoader.exists(KAYKIT_ROGUE):
		model = (load(KAYKIT_ROGUE) as PackedScene).instantiate() as Node3D
	else:
		failures.append("missing character model " + KAYKIT_ROGUE)
	if model != null:
		model.name = "Model"
		model.scale = Vector3.ONE * 0.52
		model.rotation.y = PI
		visual.add_child(model)

	# Hand lantern: small metal frame, ember core and a warm light.
	var pivot := Node3D.new()
	pivot.name = "LanternPivot"
	pivot.position = Vector3(0.4, 0.58, -0.12)
	visual.add_child(pivot)

	var lantern_root := Node3D.new()
	lantern_root.name = "LanternRoot"
	pivot.add_child(lantern_root)

	var metal := StandardMaterial3D.new()
	metal.albedo_color = Color(0.17, 0.15, 0.13)
	metal.metallic = 0.65
	metal.roughness = 0.42

	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color(1.0, 0.72, 0.36)
	ember.emission_enabled = true
	ember.emission = Color(1.0, 0.62, 0.26)
	ember.emission_energy_multiplier = 5.0

	var base_cyl := CylinderMesh.new()
	base_cyl.top_radius = 0.075
	base_cyl.bottom_radius = 0.085
	base_cyl.height = 0.035
	base_cyl.radial_segments = 12
	_add_mesh(lantern_root, "LanternBase", base_cyl, metal, Transform3D(Basis(), Vector3(0.0, -0.085, 0.0)))

	var cage := CylinderMesh.new()
	cage.top_radius = 0.072
	cage.bottom_radius = 0.072
	cage.height = 0.15
	cage.radial_segments = 10
	cage.cap_top = false
	cage.cap_bottom = false
	var cage_mat := StandardMaterial3D.new()
	cage_mat.albedo_color = Color(0.2, 0.18, 0.15, 0.35)
	cage_mat.metallic = 0.5
	cage_mat.roughness = 0.35
	cage_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_add_mesh(lantern_root, "LanternGlass", cage, cage_mat, Transform3D(Basis(), Vector3(0.0, 0.0, 0.0)))

	var flame := SphereMesh.new()
	flame.radius = 0.045
	flame.height = 0.11
	flame.radial_segments = 12
	flame.rings = 6
	_add_mesh(lantern_root, "LanternFlame", flame, ember, Transform3D(Basis(), Vector3(0.0, -0.005, 0.0)))

	var cap := CylinderMesh.new()
	cap.top_radius = 0.03
	cap.bottom_radius = 0.085
	cap.height = 0.06
	cap.radial_segments = 12
	_add_mesh(lantern_root, "LanternCap", cap, metal, Transform3D(Basis(), Vector3(0.0, 0.108, 0.0)))

	var handle := TorusMesh.new()
	handle.inner_radius = 0.05
	handle.outer_radius = 0.068
	handle.rings = 16
	handle.ring_segments = 8
	_add_mesh(lantern_root, "LanternHandle", handle, metal, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.0, 0.19, 0.0)))

	var light := OmniLight3D.new()
	light.name = "LanternLight"
	light.light_color = Color(1.0, 0.68, 0.38)
	light.light_energy = 1.7
	light.omni_range = 9.5
	light.omni_attenuation = 1.35
	light.shadow_enabled = false
	light.position = Vector3(0.0, 0.0, 0.0)
	lantern_root.add_child(light)

	# Camera rig.
	var rig := Node3D.new()
	rig.name = "CameraRig"
	rig.position = Vector3(0.0, 1.3, 0.0)
	rig.set_script(load("res://scripts/player/camera_rig.gd"))
	rig.set("target_path", NodePath(".."))
	rig.set("follow_height", 1.35)
	rig.set("start_yaw_deg", 0.0)
	rig.set("start_pitch_deg", -13.0)
	rig.set("field_of_view", 68.0)
	root.add_child(rig)

	_save_scene(root, PLAYER_PATH, failures)
	return failures


func _add_mesh(parent: Node, node_name: String, mesh: Mesh, material: Material, xform: Transform3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.material_override = material
	mi.transform = xform
	parent.add_child(mi)
	return mi


# ------------------------------------------------------------------- world ----

func _build_world() -> Array[String]:
	var failures: Array[String] = []
	var root := Node3D.new()
	root.name = "MainWorld"
	root.set_script(load("res://scripts/world/main_world.gd"))

	# --- Sky and environment ---
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.19, 0.43, 0.82)
	sky_mat.sky_horizon_color = Color(0.62, 0.78, 0.92)
	sky_mat.sky_curve = 0.11
	sky_mat.ground_bottom_color = Color(0.05, 0.07, 0.1)
	sky_mat.ground_horizon_color = Color(0.55, 0.68, 0.8)
	sky_mat.ground_curve = 0.06
	sky_mat.sun_angle_max = 14.0
	sky_mat.sun_curve = 0.08
	sky_mat.use_debanding = true

	var sky := Sky.new()
	sky.sky_material = sky_mat
	sky.radiance_size = Sky.RADIANCE_SIZE_128
	sky.process_mode = Sky.PROCESS_MODE_INCREMENTAL

	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.7, 0.84)
	env.ambient_light_energy = 0.85
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 1.0
	env.tonemap_white = 1.0
	_try_set(env, "reflected_light_source", Environment.REFLECTION_SOURCE_SKY)
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.12
	env.glow_hdr_threshold = 1.05
	env.glow_strength = 1.0
	_try_set(env, "glow_blend_mode", Environment.GLOW_BLEND_MODE_SCREEN)
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.78, 0.92)
	env.fog_light_energy = 1.0
	env.fog_sun_scatter = 0.25
	env.fog_density = 0.0016
	env.fog_sky_affect = 0.25
	_try_set(env, "fog_aerial_perspective", 0.35)
	env.ssao_enabled = true
	env.ssao_radius = 1.6
	env.ssao_intensity = 1.8
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.08
	env.adjustment_contrast = 1.04
	env.adjustment_brightness = 1.0

	var world_env := WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = env
	root.add_child(world_env)

	# --- Sun, moon, stars ---
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_color = Color(1.0, 0.93, 0.82)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.directional_shadow_max_distance = 150.0
	sun.directional_shadow_blend_splits = true
	sun.directional_shadow_split_1 = 0.08
	sun.directional_shadow_split_2 = 0.2
	sun.directional_shadow_split_3 = 0.45
	sun.shadow_bias = 0.05
	sun.shadow_normal_bias = 1.6
	sun.light_angular_distance = 0.5
	root.add_child(sun)

	var moon := DirectionalLight3D.new()
	moon.name = "Moon"
	moon.rotation_degrees = Vector3(42.0, 140.0, 0.0)
	moon.light_color = Color(0.55, 0.68, 0.98)
	moon.light_energy = 0.0
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 90.0
	moon.shadow_bias = 0.06
	moon.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	root.add_child(moon)

	root.add_child(_build_stars())

	# --- Day/night controller ---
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

	# --- Terrain ---
	var terrain := StaticBody3D.new()
	terrain.name = "Terrain"
	terrain.set_script(load("res://scripts/world/terrain.gd"))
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

	# --- The first beacon ---
	var beacon := Node3D.new()
	beacon.name = "Beacon"
	beacon.position = BEACON_POS
	beacon.set_script(load("res://scripts/world/beacon.gd"))
	root.add_child(beacon)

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

	_save_scene(root, WORLD_PATH, failures)
	return failures


func _build_stars() -> MeshInstance3D:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var count: int = 720
	var radius: float = 430.0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners: Array[Vector2] = [Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)]
	var uvs: Array[Vector2] = [Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0)]
	var tints: Array[Color] = []
	for i in count:
		var dir := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(0.04, 1.0), rng.randf_range(-1.0, 1.0)).normalized()
		var center := dir * radius
		var right := dir.cross(Vector3.UP).normalized()
		if right.length() < 0.01:
			right = Vector3.RIGHT
		var up := right.cross(dir).normalized()
		var size: float = rng.randf_range(0.9, 1.8) * (1.9 if rng.randf() < 0.07 else 1.0)
		var bright: float = rng.randf_range(0.55, 1.0)
		var tint := Color(0.8 + 0.2 * rng.randf(), 0.86 + 0.1 * rng.randf(), 1.0, bright)
		tints.append(tint)
		for k in 4:
			st.set_color(tint)
			st.set_uv(uvs[k])
			st.add_vertex(center + right * corners[k].x * size + up * corners[k].y * size)
	for i in count:
		for idx in [0, 2, 1, 0, 3, 2]:
			st.add_index(i * 4 + idx)
	var mesh: ArrayMesh = st.commit()

	var stars_mat := ShaderMaterial.new()
	stars_mat.shader = load("res://assets/shaders/starfield.gdshader")
	stars_mat.set_shader_parameter("star_opacity", 0.0)

	var stars := MeshInstance3D.new()
	stars.name = "Stars"
	stars.mesh = mesh
	stars.material_override = stars_mat
	stars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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

	_save_scene(root, MENU_PATH, failures)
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


func _set_owner_recursive(node: Node, owner_root: Node) -> void:
	for child in node.get_children():
		child.owner = owner_root
		if child.scene_file_path.is_empty():
			_set_owner_recursive(child, owner_root)


func _save_scene(root: Node, path: String, failures: Array[String]) -> void:
	_set_owner_recursive(root, root)
	var packed := PackedScene.new()
	var pack_error := packed.pack(root)
	if pack_error != OK:
		failures.append("pack(%s) failed: %d" % [path, pack_error])
		root.free()
		return
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var save_error := ResourceSaver.save(packed, path)
	if save_error != OK:
		failures.append("save(%s) failed: %d" % [path, save_error])
	else:
		print("[build_scenes] wrote %s (%d bytes)" % [path, FileAccess.open(path, FileAccess.READ).get_length()])
	root.free()
