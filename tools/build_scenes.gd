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
const HALF := 120.0

var _world_root: Node3D


func _init() -> void:
	print("Building scenes...")
	_build_world()
	_build_menu()
	quit()


func _build_world() -> void:
	_world_root = Node3D.new()
	_world_root.name = "World"

	# WorldEnvironment
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	_world_root.add_child(we)

	# Sun
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.transform = Transform3D(0.8660254, -0.35355338, 0.35355338, 0, 0.70710677, 0.70710677, -0.5, -0.6123724, 0.6123724, 0, 0, 0)
	sun.light_color = Color(1, 0.96, 0.88, 1)
	sun.light_energy = 1.2
	_world_root.add_child(sun)

	# Moon
	var moon := DirectionalLight3D.new()
	moon.name = "Moon"
	moon.transform = Transform3D(0.49999997, 0.43301272, -0.75, 0, 0.8660254, 0.5, 0.86602545, -0.24999999, 0.43301266, 0, 0, 0)
	moon.visible = false
	moon.light_color = Color(0.55, 0.68, 0.98, 1)
	moon.light_energy = 0.3
	_world_root.add_child(moon)

	# DayNight
	var day_night := Node3D.new()
	day_night.name = "DayNight"
	day_night.set_script(load("res://scripts/world/day_night.gd"))
	day_night.set("sun_path", NodePath("../Sun"))
	day_night.set("moon_path", NodePath("../Moon"))
	day_night.set("environment_path", NodePath("../WorldEnvironment"))
	day_night.set("stars_path", NodePath("../Stars"))
	day_night.set("time_of_day", 16.3)
	_world_root.add_child(day_night)

	# Terrain
	var terrain := Node3D.new()
	terrain.name = "Terrain"
	terrain.set_script(load("res://scripts/world/terrain_streamer.gd"))
	_world_root.add_child(terrain)

	# Water
	var water := MeshInstance3D.new()
	water.name = "Water"
	water.transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.12, 0)
	water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var water_mat := ShaderMaterial.new()
	water_mat.shader = load("res://assets/shaders/water.gdshader")
	water.material_override = water_mat
	var plane := PlaneMesh.new()
	plane.size = Vector2(900, 900)
	water.mesh = plane
	_world_root.add_child(water)

	# WorldBuilder
	var wb := Node3D.new()
	wb.name = "WorldBuilder"
	wb.set_script(load("res://scripts/world/world_builder.gd"))
	_world_root.add_child(wb)

	# Beacons
	for i in 5:
		var b := Node3D.new()
		b.name = "Beacon" if i == 0 else "Beacon%d" % (i + 1)
		b.set_script(load("res://scripts/world/beacon.gd"))
		if i > 0:
			b.set("beacon_name", "Beacon %d" % (i + 1))
		_world_root.add_child(b)

	# Regions
	var region_specs := [
		{"name": "AshfallReach", "script": "res://scripts/world/ashfall_reach.gd", "center": Vector2(0, -130)},
		{"name": "Cinderhold", "script": "res://scripts/world/cinderhold.gd", "center": Vector2(0, -120)},
		{"name": "GlassFen", "script": "res://scripts/world/glass_fen.gd", "center": Vector2(0, 130)},
		{"name": "Reedwater", "script": "res://scripts/world/reedwater.gd", "center": Vector2(0, 120)},
		{"name": "FrostfallShelf", "script": "res://scripts/world/frostfall_shelf.gd", "center": Vector2(130, 0)},
		{"name": "Hearthstone", "script": "res://scripts/world/hearthstone.gd", "center": Vector2(120, 0)},
		{"name": "DrownedMarket", "script": "res://scripts/world/drowned_market.gd", "center": Vector2(-130, 0)},
		{"name": "Saltgate", "script": "res://scripts/world/saltgate.gd", "center": Vector2(-120, 0)},
		{"name": "ThunderSteppe", "script": "res://scripts/world/thunder_steppe.gd", "center": Vector2(-130, -130)},
		{"name": "WindcallCamp", "script": "res://scripts/world/windcall_camp.gd", "center": Vector2(-120, -120)},
		{"name": "SunkenCrownSpire", "script": "res://scripts/world/sunken_crown_spire.gd", "center": Vector2(0, -170)},
		{"name": "LanternRest", "script": "res://scripts/world/lantern_rest.gd", "center": Vector2(0, -170)},
		{"name": "LanternOrchard", "script": "res://scripts/world/lantern_orchard.gd", "center": Vector2(130, -130)},
		{"name": "Fruitmere", "script": "res://scripts/world/fruitmere.gd", "center": Vector2(120, -120)},
		{"name": "SaltwindTerraces", "script": "res://scripts/world/saltwind_terraces.gd", "center": Vector2(200, -130)},
		{"name": "Brinewatch", "script": "res://scripts/world/brinewatch.gd", "center": Vector2(190, -120)},
		{"name": "HollowObservatory", "script": "res://scripts/world/hollow_observatory.gd", "center": Vector2(200, 130)},
		{"name": "Starfall", "script": "res://scripts/world/starfall.gd", "center": Vector2(190, 120)},
		{"name": "StarfallRise", "script": "res://scripts/world/starfall_rise.gd", "center": Vector2(-100, 90)},
	]
	for spec in region_specs:
		var n := Node3D.new()
		n.name = spec["name"]
		var c: Vector2 = spec["center"]
		n.position = Vector3(c.x, 0, c.y)
		if get_node_or_null(spec["name"]) == null:
			n.set_script(load(spec["script"]))
		_world_root.add_child(n)

	# Player
	var player_scene := load(PLAYER_PATH) as PackedScene
	var player := player_scene.instantiate() as CharacterBody3D
	player.name = "Player"
	player.transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 10, 5.2, 50)
	player.collision_layer = 2
	player.floor_max_angle = 0.83775806
	player.floor_snap_length = 0.35
	player.set_script(load("res://scripts/player/player.gd"))
	player.set("camera_rig_path", NodePath("CameraRig"))
	player.set("visual_path", NodePath("Visual"))
	player.set("model_path", NodePath("Visual/Model"))
	player.set("lantern_light_path", NodePath("Visual/LanternPivot/LanternRoot/LanternLight"))
	_world_root.add_child(player)

	# HUD
	var hud := CanvasLayer.new()
	hud.name = "HUD"
	hud.set_script(load("res://scripts/ui/hud.gd"))
	_world_root.add_child(hud)

	# Weather
	var weather := Node.new()
	weather.name = "Weather"
	weather.set_script(load("res://scripts/world/weather.gd"))
	_world_root.add_child(weather)

	# Stars
	var stars := MeshInstance3D.new()
	stars.name = "Stars"
	stars.set_script(load("res://scripts/world/starfield.gd"))
	_world_root.add_child(stars)

	# Save
	var packed := PackedScene.new()
	packed.pack(_world_root)
	var err := ResourceSaver.save(packed, WORLD_PATH)
	print("main_world.tscn saved: ", err)


func _build_menu() -> void:
	pass
