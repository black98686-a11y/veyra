extends Node
## Scene generator: run from the editor (Tools → Run Script) to regenerate scenes/world/main_world.tscn.
## Keeps the .tscn small and diffable by emitting only the node tree + ext_resources.

@tool

const SCRIPTS := {
	"main_world": "res://scripts/world/main_world.gd",
	"day_night": "res://scripts/world/day_night.gd",
	"terrain_streamer": "res://scripts/world/terrain_streamer.gd",
	"world_builder": "res://scripts/world/world_builder.gd",
	"beacon": "res://scripts/world/beacon.gd",
	"ashfall_reach": "res://scripts/world/ashfall_reach.gd",
	"cinderhold": "res://scripts/world/cinderhold.gd",
	"glass_fen": "res://scripts/world/glass_fen.gd",
	"reedwater": "res://scripts/world/reedwater.gd",
	"frostfall_shelf": "res://scripts/world/frostfall_shelf.gd",
	"hearthstone": "res://scripts/world/hearthstone.gd",
	"drowned_market": "res://scripts/world/drowned_market.gd",
	"saltgate": "res://scripts/world/saltgate.gd",
	"thunder_steppe": "res://scripts/world/thunder_steppe.gd",
	"windcall_camp": "res://scripts/world/windcall_camp.gd",
	"sunken_crown_spire": "res://scripts/world/sunken_crown_spire.gd",
	"lantern_rest": "res://scripts/world/lantern_rest.gd",
	"lantern_orchard": "res://scripts/world/lantern_orchard.gd",
	"fruitmere": "res://scripts/world/fruitmere.gd",
	"saltwind_terraces": "res://scripts/world/saltwind_terraces.gd",
	"brinewatch": "res://scripts/world/brinewatch.gd",
	"hollow_observatory": "res://scripts/world/hollow_observatory.gd",
	"starfall": "res://scripts/world/starfall.gd",
	"starfall_rise": "res://scripts/world/starfall_rise.gd",
}


func _run() -> void:
	var root := Node3D.new()
	root.name = "World"

	# World environment + lights
	var we := WorldEnvironment.new()
	we.name = "WorldEnvironment"
	root.add_child(we)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	root.add_child(sun)

	var moon := DirectionalLight3D.new()
	moon.name = "Moon"
	root.add_child(moon)

	var day_night := Node3D.new()
	day_night.name = "DayNight"
	root.add_child(day_night)

	var terrain := Node3D.new()
	terrain.name = "Terrain"
	root.add_child(terrain)

	var water := MeshInstance3D.new()
	water.name = "Water"
	root.add_child(water)

	var wb := Node3D.new()
	wb.name = "WorldBuilder"
	root.add_child(wb)

	# Beacons
	for i in 5:
		var b := Node3D.new()
		b.name = "Beacon" if i == 0 else "Beacon%d" % (i + 1)
		root.add_child(b)

	# Regions
	var region_specs := [
		{"name": "AshfallReach", "center": Vector3(0, 15.265625, -130)},
		{"name": "Cinderhold", "center": Vector3(0, 14, -120)},
		{"name": "GlassFen", "center": Vector3(0, 1, 130)},
		{"name": "Reedwater", "center": Vector3(0, 1, 120)},
		{"name": "FrostfallShelf", "center": Vector3(130, 12, 0)},
		{"name": "Hearthstone", "center": Vector3(120, 12, 0)},
		{"name": "DrownedMarket", "center": Vector3(-130, 3, 0)},
		{"name": "Saltgate", "center": Vector3(-120, 3, 0)},
		{"name": "ThunderSteppe", "center": Vector3(-130, 8, -130)},
		{"name": "WindcallCamp", "center": Vector3(-120, 8, -120)},
		{"name": "SunkenCrownSpire", "center": Vector3(0, 18, -170)},
		{"name": "LanternRest", "center": Vector3(0, 18, -170)},
		{"name": "LanternOrchard", "center": Vector3(130, 6, -130)},
		{"name": "Fruitmere", "center": Vector3(120, 6, -120)},
		{"name": "SaltwindTerraces", "center": Vector3(200, 9, -130)},
		{"name": "Brinewatch", "center": Vector3(190, 9, -120)},
		{"name": "HollowObservatory", "center": Vector3(200, 10, 130)},
		{"name": "Starfall", "center": Vector3(190, 10, 120)},
		{"name": "StarfallRise", "center": Vector3(-100, 9, 90)},
	]
	for spec in region_specs:
		var n := Node3D.new()
		n.name = spec["name"]
		n.position = spec["center"]
		root.add_child(n)

	# Player + HUD + Weather + Stars
	var player := CharacterBody3D.new()
	player.name = "Player"
	root.add_child(player)

	var hud := CanvasLayer.new()
	hud.name = "HUD"
	root.add_child(hud)

	var weather := Node.new()
	weather.name = "Weather"
	root.add_child(weather)

	var stars := MeshInstance3D.new()
	stars.name = "Stars"
	root.add_child(stars)

	# Save to disk
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, "res://scenes/world/main_world.tscn")
