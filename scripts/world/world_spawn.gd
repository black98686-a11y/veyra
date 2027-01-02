extends RefCounted
class_name WorldSpawn
## Region spawn and layout helpers for the main world.

static func ensure_region_nodes(root: Node) -> void:
	var specs: Array = []
	for path in ["res://data/world/region_nodes.json", "res://data/world/region_nodes_b.json", "res://data/world/region_nodes_c.json", "res://data/world/region_nodes_d.json", "res://data/world/region_nodes_e.json"]:
		var f := FileAccess.open(path, FileAccess.READ)
		if f != null:
			var txt := f.get_as_text()
			f.close()
			var parsed = JSON.parse_string(txt)
			if parsed is Array:
				specs.append_array(parsed)
	for spec in specs:
		if root.get_node_or_null(spec["name"]) != null:
			continue
		var n := Node3D.new()
		n.name = spec["name"]
		var c: Array = spec["center"]
		var cx: float = float(c[0])
		var cz: float = float(c[1])
		n.position = Vector3(cx, WorldLayout.height_at(cx, cz), cz)
		n.set_script(load(spec["script"]))
		root.add_child(n)

static func setup_gameplay(main: Node) -> void:
	if main.weather != null:
		main.weather.weather_changed.connect(main._on_weather_changed)
		main._on_weather_changed(main.weather.current_state)
	if main.player != null:
		if SceneFlow.dungeon_return_pending:
			main.player.global_position = SceneFlow.dungeon_return_point
			main.player.spawn_position = SceneFlow.dungeon_return_point
			main.player.health = SceneFlow.dungeon_return_health
			SceneFlow.dungeon_return_pending = false
		else:
			var spawn: Vector3 = WorldLayout.spawn_point()
			main.player.global_position = spawn
			main.player.spawn_position = spawn
		if main.terrain != null:
			main.terrain.set_target(main.player)
		if main.player.camera_rig != null:
			main.player.camera_rig.yaw = 0.0
			main.player.camera_rig.pitch = deg_to_rad(-13.0)
			main.player.camera_rig._follow(1.0, true)
	for b in main.beacons:
		if b != null:
			b.kindled.connect(main._on_beacon_kindled)
	if main.beacon != null and not main.beacons.has(main.beacon):
		main.beacons.append(main.beacon)
	if main.hud != null:
		main.hud.set_objective("Follow the dirt trail up the hill and kindle Aurel's Lantern, the first of the five lost beacons.")
		main.hud.set_beacons(0, main.TOTAL_BEACONS)
		main.hud.pause_changed.connect(main._on_pause_changed)
		if not SceneFlow.are_assets_ready():
			main.hud.show_toast("Third-party assets are missing. Run scripts/fetch_assets.sh, then restart.", 12.0)
	main.dialogue_box = (load("res://scripts/ui/dialogue_box.gd") as Script).new()
	if main.hud != null:
		main.hud.add_child(main.dialogue_box)
	ensure_region_nodes(main)
	main.world_map = WorldMapPanel.new()
	main.world_map.player = main.player
	main.world_map.beacons = main.beacons
	main.world_map.villages = [WorldLayout.VILLAGE_CENTER, WorldLayout.VILLAGE2_CENTER, WorldLayout.VILLAGE3_CENTER, WorldLayout.CINDERHOLD_CENTER, WorldLayout.REEDWATER_CENTER, WorldLayout.HEARTHSTONE_CENTER, WorldLayout.SALTGATE_CENTER, WorldLayout.WINDCALL_CENTER, WorldLayout.SPIRE_CENTER, WorldLayout.FRUITMERE_CENTER, WorldLayout.BRINEWATCH_CENTER, WorldLayout.STARFALL_CENTER, WorldLayout.MIRRORHOLD_CENTER, WorldLayout.RUSSET_WOOD_CENTER, WorldLayout.WHITE_SCARP_CENTER, WorldLayout.SALT_WASTE_CENTER, WorldLayout.JADE_THICKET_CENTER, WorldLayout.FALLEN_CITY_CENTER, WorldLayout.GLASS_FEN_CENTER, WorldLayout.COPPER_STEPS_CENTER, WorldLayout.STEAM_BASIN_CENTER, WorldLayout.SPORE_WOOD_CENTER, WorldLayout.SUNKEN_STEPS_CENTER, WorldLayout.SAFFRON_STEPPE_CENTER, WorldLayout.FROST_QUARRY_CENTER]
	main.world_map.fast_travel_points = [WorldLayout.CINDERHOLD_CENTER, WorldLayout.REEDWATER_CENTER, WorldLayout.HEARTHSTONE_CENTER, WorldLayout.SALTGATE_CENTER, WorldLayout.WINDCALL_CENTER, WorldLayout.SPIRE_CENTER, WorldLayout.FRUITMERE_CENTER, WorldLayout.BRINEWATCH_CENTER, WorldLayout.STARFALL_CENTER, WorldLayout.STARFALL_RISE_CENTER, WorldLayout.BLACKGLASS_COVE_CENTER, WorldLayout.MIRRORHOLD_CENTER, WorldLayout.RUSSET_WOOD_CENTER, WorldLayout.WHITE_SCARP_CENTER, WorldLayout.SALT_WASTE_CENTER, WorldLayout.JADE_THICKET_CENTER, WorldLayout.FALLEN_CITY_CENTER, WorldLayout.GLASS_FEN_CENTER, WorldLayout.COPPER_STEPS_CENTER, WorldLayout.STEAM_BASIN_CENTER, WorldLayout.SPORE_WOOD_CENTER, WorldLayout.SUNKEN_STEPS_CENTER, WorldLayout.SAFFRON_STEPPE_CENTER, WorldLayout.FROST_QUARRY_CENTER]
	main.world_map.fast_travel_callback = main.fast_travel_to_beacon
	if main.hud != null:
		main.hud.add_child(main.world_map)
		main.world_map.position = Vector2(20, 80)
	main._update_clock()

