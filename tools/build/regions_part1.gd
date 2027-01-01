extends RefCounted
class_name BuildRegionsPart1


static func build(root: Node3D) -> void:
		var ashfall_reach := Node3D.new()
		ashfall_reach.name = "AshfallReach"
		ashfall_reach.position = Vector3(WorldLayout.ASHFALL_CENTER.x, WorldLayout.height_at(WorldLayout.ASHFALL_CENTER.x, WorldLayout.ASHFALL_CENTER.y), WorldLayout.ASHFALL_CENTER.y)
		ashfall_reach.set_script(load("res://scripts/world/ashfall_reach.gd"))
		root.add_child(ashfall_reach)

		var glass_fen := Node3D.new()
		glass_fen.name = "GlassFen"
		glass_fen.position = Vector3(WorldLayout.GLASSFEN_CENTER.x, WorldLayout.height_at(WorldLayout.GLASSFEN_CENTER.x, WorldLayout.GLASSFEN_CENTER.y), WorldLayout.GLASSFEN_CENTER.y)
		glass_fen.set_script(load("res://scripts/world/glass_fen.gd"))
		root.add_child(glass_fen)

		var frostfall_shelf := Node3D.new()
		frostfall_shelf.name = "FrostfallShelf"
		frostfall_shelf.position = Vector3(WorldLayout.FROSTFALL_CENTER.x, WorldLayout.height_at(WorldLayout.FROSTFALL_CENTER.x, WorldLayout.FROSTFALL_CENTER.y), WorldLayout.FROSTFALL_CENTER.y)
		frostfall_shelf.set_script(load("res://scripts/world/frostfall_shelf.gd"))
		root.add_child(frostfall_shelf)

		var drowned_market := Node3D.new()
		drowned_market.name = "DrownedMarket"
		drowned_market.position = Vector3(WorldLayout.DROWNED_CENTER.x, WorldLayout.height_at(WorldLayout.DROWNED_CENTER.x, WorldLayout.DROWNED_CENTER.y), WorldLayout.DROWNED_CENTER.y)
		drowned_market.set_script(load("res://scripts/world/drowned_market.gd"))
		root.add_child(drowned_market)

		var thunder_steppe := Node3D.new()
		thunder_steppe.name = "ThunderSteppe"
		thunder_steppe.position = Vector3(WorldLayout.THUNDER_CENTER.x, WorldLayout.height_at(WorldLayout.THUNDER_CENTER.x, WorldLayout.THUNDER_CENTER.y), WorldLayout.THUNDER_CENTER.y)
		thunder_steppe.set_script(load("res://scripts/world/thunder_steppe.gd"))
		root.add_child(thunder_steppe)

		var sunken_crown_spire := Node3D.new()
		sunken_crown_spire.name = "SunkenCrownSpire"
		sunken_crown_spire.position = Vector3(WorldLayout.SPIRE_CENTER.x, WorldLayout.height_at(WorldLayout.SPIRE_CENTER.x, WorldLayout.SPIRE_CENTER.y), WorldLayout.SPIRE_CENTER.y)
		sunken_crown_spire.set_script(load("res://scripts/world/sunken_crown_spire.gd"))
		root.add_child(sunken_crown_spire)

		var lantern_orchard := Node3D.new()
		lantern_orchard.name = "LanternOrchard"
		lantern_orchard.position = Vector3(WorldLayout.ORCHARD_CENTER.x, WorldLayout.height_at(WorldLayout.ORCHARD_CENTER.x, WorldLayout.ORCHARD_CENTER.y), WorldLayout.ORCHARD_CENTER.y)
		lantern_orchard.set_script(load("res://scripts/world/lantern_orchard.gd"))
		root.add_child(lantern_orchard)

		var saltwind_terracess := Node3D.new()
		saltwind_terracess.name = "SaltwindTerraces"
		saltwind_terracess.position = Vector3(WorldLayout.TERRACE_CENTER.x, WorldLayout.height_at(WorldLayout.TERRACE_CENTER.x, WorldLayout.TERRACE_CENTER.y), WorldLayout.TERRACE_CENTER.y)
		saltwind_terracess.set_script(load("res://scripts/world/saltwind_terracess.gd"))
		root.add_child(saltwind_terracess)

		var hollow_observatory := Node3D.new()
		hollow_observatory.name = "HollowObservatory"
		hollow_observatory.position = Vector3(WorldLayout.OBSERVATORY_CENTER.x, WorldLayout.height_at(WorldLayout.OBSERVATORY_CENTER.x, WorldLayout.OBSERVATORY_CENTER.y), WorldLayout.OBSERVATORY_CENTER.y)
		hollow_observatory.set_script(load("res://scripts/world/hollow_observatory.gd"))
		root.add_child(hollow_observatory)

		var starfall_rise := Node3D.new()
		starfall_rise.name = "StarfallRise"
		starfall_rise.position = Vector3(WorldLayout.STARFALL_RISE_CENTER.x, WorldLayout.height_at(WorldLayout.STARFALL_RISE_CENTER.x, WorldLayout.STARFALL_RISE_CENTER.y), WorldLayout.STARFALL_RISE_CENTER.y)
		starfall_rise.set_script(load("res://scripts/world/starfall_rise.gd"))
		root.add_child(starfall_rise)
