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

	# --- New regions (Ashfall Reach, Glass Fen) ---
	var ashfall := Node3D.new()
	ashfall.name = "AshfallReach"
	ashfall.position = Vector3(WorldLayout.ASHFALL_CENTER.x, WorldLayout.height_at(WorldLayout.ASHFALL_CENTER.x, WorldLayout.ASHFALL_CENTER.y), WorldLayout.ASHFALL_CENTER.y)
	ashfall.set_script(load("res://scripts/world/ashfall_reach.gd"))
	root.add_child(ashfall)

	var cinderhold := Node3D.new()
	cinderhold.name = "Cinderhold"
	cinderhold.position = Vector3(WorldLayout.CINDERHOLD_CENTER.x, WorldLayout.height_at(WorldLayout.CINDERHOLD_CENTER.x, WorldLayout.CINDERHOLD_CENTER.y), WorldLayout.CINDERHOLD_CENTER.y)
	cinderhold.set_script(load("res://scripts/world/cinderhold.gd"))
	root.add_child(cinderhold)

	var glassfen := Node3D.new()
	glassfen.name = "GlassFen"
	glassfen.position = Vector3(WorldLayout.GLASSFEN_CENTER.x, WorldLayout.height_at(WorldLayout.GLASSFEN_CENTER.x, WorldLayout.GLASSFEN_CENTER.y), WorldLayout.GLASSFEN_CENTER.y)
	glassfen.set_script(load("res://scripts/world/glass_fen.gd"))
	root.add_child(glassfen)

	var reedwater := Node3D.new()
	reedwater.name = "Reedwater"
	reedwater.position = Vector3(WorldLayout.REEDWATER_CENTER.x, WorldLayout.height_at(WorldLayout.REEDWATER_CENTER.x, WorldLayout.REEDWATER_CENTER.y), WorldLayout.REEDWATER_CENTER.y)
	reedwater.set_script(load("res://scripts/world/reedwater.gd"))
	root.add_child(reedwater)

	var frostfall := Node3D.new()
	frostfall.name = "FrostfallShelf"
	frostfall.position = Vector3(WorldLayout.FROSTFALL_CENTER.x, WorldLayout.height_at(WorldLayout.FROSTFALL_CENTER.x, WorldLayout.FROSTFALL_CENTER.y), WorldLayout.FROSTFALL_CENTER.y)
	frostfall.set_script(load("res://scripts/world/frostfall_shelf.gd"))
	root.add_child(frostfall)

	var hearthstone := Node3D.new()
	hearthstone.name = "Hearthstone"
	hearthstone.position = Vector3(WorldLayout.HEARTHSTONE_CENTER.x, WorldLayout.height_at(WorldLayout.HEARTHSTONE_CENTER.x, WorldLayout.HEARTHSTONE_CENTER.y), WorldLayout.HEARTHSTONE_CENTER.y)
	hearthstone.set_script(load("res://scripts/world/hearthstone.gd"))
	root.add_child(hearthstone)

	var drowned := Node3D.new()
	drowned.name = "DrownedMarket"
	drowned.position = Vector3(WorldLayout.DROWNED_CENTER.x, WorldLayout.height_at(WorldLayout.DROWNED_CENTER.x, WorldLayout.DROWNED_CENTER.y), WorldLayout.DROWNED_CENTER.y)
	drowned.set_script(load("res://scripts/world/drowned_market.gd"))
	root.add_child(drowned)

	var saltgate := Node3D.new()
	saltgate.name = "Saltgate"
	saltgate.position = Vector3(WorldLayout.SALTGATE_CENTER.x, WorldLayout.height_at(WorldLayout.SALTGATE_CENTER.x, WorldLayout.SALTGATE_CENTER.y), WorldLayout.SALTGATE_CENTER.y)
	saltgate.set_script(load("res://scripts/world/saltgate.gd"))
	root.add_child(saltgate)

	var thunder := Node3D.new()
	thunder.name = "ThunderSteppe"
	thunder.position = Vector3(WorldLayout.THUNDER_CENTER.x, WorldLayout.height_at(WorldLayout.THUNDER_CENTER.x, WorldLayout.THUNDER_CENTER.y), WorldLayout.THUNDER_CENTER.y)
	thunder.set_script(load("res://scripts/world/thunder_steppe.gd"))
	root.add_child(thunder)

	var windcall := Node3D.new()
	windcall.name = "WindcallCamp"
	windcall.position = Vector3(WorldLayout.WINDCALL_CENTER.x, WorldLayout.height_at(WorldLayout.WINDCALL_CENTER.x, WorldLayout.WINDCALL_CENTER.y), WorldLayout.WINDCALL_CENTER.y)
	windcall.set_script(load("res://scripts/world/windcall_camp.gd"))
	root.add_child(windcall)

	var spire := Node3D.new()
	spire.name = "SunkenCrownSpire"
	spire.position = Vector3(WorldLayout.SPIRE_CENTER.x, WorldLayout.height_at(WorldLayout.SPIRE_CENTER.x, WorldLayout.SPIRE_CENTER.y), WorldLayout.SPIRE_CENTER.y)
	spire.set_script(load("res://scripts/world/sunken_crown_spire.gd"))
	root.add_child(spire)

	var lantern_rest := Node3D.new()
	lantern_rest.name = "LanternRest"
	lantern_rest.position = Vector3(WorldLayout.SPIRE_CENTER.x, WorldLayout.height_at(WorldLayout.SPIRE_CENTER.x, WorldLayout.SPIRE_CENTER.y), WorldLayout.SPIRE_CENTER.y)
	lantern_rest.set_script(load("res://scripts/world/lantern_rest.gd"))
	root.add_child(lantern_rest)

	var lantern_orchard := Node3D.new()
	lantern_orchard.name = "LanternOrchard"
	lantern_orchard.position = Vector3(WorldLayout.ORCHARD_CENTER.x, WorldLayout.height_at(WorldLayout.ORCHARD_CENTER.x, WorldLayout.ORCHARD_CENTER.y), WorldLayout.ORCHARD_CENTER.y)
	lantern_orchard.set_script(load("res://scripts/world/lantern_orchard.gd"))
	root.add_child(lantern_orchard)

	var fruitmere := Node3D.new()
	fruitmere.name = "Fruitmere"
	fruitmere.position = Vector3(WorldLayout.FRUITMERE_CENTER.x, WorldLayout.height_at(WorldLayout.FRUITMERE_CENTER.x, WorldLayout.FRUITMERE_CENTER.y), WorldLayout.FRUITMERE_CENTER.y)
	fruitmere.set_script(load("res://scripts/world/fruitmere.gd"))
	root.add_child(fruitmere)

	var saltwind_terraces := Node3D.new()
	saltwind_terraces.name = "SaltwindTerraces"
	saltwind_terraces.position = Vector3(WorldLayout.TERRACE_CENTER.x, WorldLayout.height_at(WorldLayout.TERRACE_CENTER.x, WorldLayout.TERRACE_CENTER.y), WorldLayout.TERRACE_CENTER.y)
	saltwind_terraces.set_script(load("res://scripts/world/saltwind_terraces.gd"))
	root.add_child(saltwind_terraces)

	var brinewatch := Node3D.new()
	brinewatch.name = "Brinewatch"
	brinewatch.position = Vector3(WorldLayout.BRINEWATCH_CENTER.x, WorldLayout.height_at(WorldLayout.BRINEWATCH_CENTER.x, WorldLayout.BRINEWATCH_CENTER.y), WorldLayout.BRINEWATCH_CENTER.y)
	brinewatch.set_script(load("res://scripts/world/brinewatch.gd"))
	root.add_child(brinewatch)

	var hollow_observatory := Node3D.new()
	hollow_observatory.name = "HollowObservatory"
	hollow_observatory.position = Vector3(WorldLayout.OBSERVATORY_CENTER.x, WorldLayout.height_at(WorldLayout.OBSERVATORY_CENTER.x, WorldLayout.OBSERVATORY_CENTER.y), WorldLayout.OBSERVATORY_CENTER.y)
	hollow_observatory.set_script(load("res://scripts/world/hollow_observatory.gd"))
	root.add_child(hollow_observatory)

	var starfall := Node3D.new()
	starfall.name = "Starfall"
	starfall.position = Vector3(WorldLayout.STARFALL_CENTER.x, WorldLayout.height_at(WorldLayout.STARFALL_CENTER.x, WorldLayout.STARFALL_CENTER.y), WorldLayout.STARFALL_CENTER.y)
	starfall.set_script(load("res://scripts/world/starfall.gd"))
	root.add_child(starfall)

	var starfall_rise := Node3D.new()
	starfall_rise.name = "StarfallRise"
	starfall_rise.position = Vector3(WorldLayout.STARFALL_RISE_CENTER.x, WorldLayout.height_at(WorldLayout.STARFALL_RISE_CENTER.x, WorldLayout.STARFALL_RISE_CENTER.y), WorldLayout.STARFALL_RISE_CENTER.y)
	starfall_rise.set_script(load("res://scripts/world/starfall_rise.gd"))
	root.add_child(starfall_rise)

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

	_save_scene(root, WORLD_PATH, failures)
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
