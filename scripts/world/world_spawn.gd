extends RefCounted
class_name WorldSpawn
## Region spawn and layout helpers for the main world.

static func ensure_region_nodes(root: Node) -> void:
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
		{"name": "RussetWood", "script": "res://scripts/world/russet_wood.gd", "center": WorldLayout.RUSSET_WOOD_CENTER},
		{"name": "Fallhollow", "script": "res://scripts/world/fallhollow.gd", "center": WorldLayout.RUSSET_WOOD_CENTER},
		{"name": "WhiteScarp", "script": "res://scripts/world/white_scarp.gd", "center": WorldLayout.WHITE_SCARP_CENTER},
		{"name": "Snowgate", "script": "res://scripts/world/snowgate.gd", "center": WorldLayout.WHITE_SCARP_CENTER},
		{"name": "SaltWaste", "script": "res://scripts/world/salt_waste.gd", "center": WorldLayout.SALT_WASTE_CENTER},
		{"name": "Saltmere", "script": "res://scripts/world/saltmere.gd", "center": WorldLayout.SALT_WASTE_CENTER},
	]
	for spec in specs:
		if root.get_node_or_null(spec["name"]) != null:
			continue
		var n := Node3D.new()
		n.name = spec["name"]
		var c: Vector2 = spec["center"]
		n.position = Vector3(c.x, WorldLayout.height_at(c.x, c.y), c.y)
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
	main.world_map.villages = [WorldLayout.VILLAGE_CENTER, WorldLayout.VILLAGE2_CENTER, WorldLayout.VILLAGE3_CENTER, WorldLayout.CINDERHOLD_CENTER, WorldLayout.REEDWATER_CENTER, WorldLayout.HEARTHSTONE_CENTER, WorldLayout.SALTGATE_CENTER, WorldLayout.WINDCALL_CENTER, WorldLayout.SPIRE_CENTER, WorldLayout.FRUITMERE_CENTER, WorldLayout.BRINEWATCH_CENTER, WorldLayout.STARFALL_CENTER, WorldLayout.MIRRORHOLD_CENTER, WorldLayout.RUSSET_WOOD_CENTER, WorldLayout.WHITE_SCARP_CENTER, WorldLayout.SALT_WASTE_CENTER]
	main.world_map.fast_travel_points = [WorldLayout.CINDERHOLD_CENTER, WorldLayout.REEDWATER_CENTER, WorldLayout.HEARTHSTONE_CENTER, WorldLayout.SALTGATE_CENTER, WorldLayout.WINDCALL_CENTER, WorldLayout.SPIRE_CENTER, WorldLayout.FRUITMERE_CENTER, WorldLayout.BRINEWATCH_CENTER, WorldLayout.STARFALL_CENTER, WorldLayout.STARFALL_RISE_CENTER, WorldLayout.BLACKGLASS_COVE_CENTER, WorldLayout.MIRRORHOLD_CENTER, WorldLayout.RUSSET_WOOD_CENTER, WorldLayout.WHITE_SCARP_CENTER, WorldLayout.SALT_WASTE_CENTER]
	main.world_map.fast_travel_callback = main.fast_travel_to_beacon
	if main.hud != null:
		main.hud.add_child(main.world_map)
		main.world_map.position = Vector2(20, 80)
	main._update_clock()

