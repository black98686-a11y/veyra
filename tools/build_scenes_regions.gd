extends RefCounted
class_name BuildScenesRegions


static func build_regions(root: Node3D) -> void:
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

		var blackglass_coast := Node3D.new()
		blackglass_coast.name = "BlackglassCoast"
		blackglass_coast.position = Vector3(WorldLayout.BLACKGLASS_COAST_CENTER.x, WorldLayout.height_at(WorldLayout.BLACKGLASS_COAST_CENTER.x, WorldLayout.BLACKGLASS_COAST_CENTER.y), WorldLayout.BLACKGLASS_COAST_CENTER.y)
		blackglass_coast.set_script(load("res://scripts/world/blackglass_coast.gd"))
		root.add_child(blackglass_coast)

		var blackglass_cove := Node3D.new()
		blackglass_cove.name = "BlackglassCove"
		blackglass_cove.position = Vector3(WorldLayout.BLACKGLASS_COVE_CENTER.x, WorldLayout.height_at(WorldLayout.BLACKGLASS_COVE_CENTER.x, WorldLayout.BLACKGLASS_COVE_CENTER.y), WorldLayout.BLACKGLASS_COVE_CENTER.y)
		blackglass_cove.set_script(load("res://scripts/world/blackglass_cove.gd"))
		root.add_child(blackglass_cove)

		var mirrorhold := Node3D.new()
		mirrorhold.name = "Mirrorhold"
		mirrorhold.position = Vector3(WorldLayout.MIRRORHOLD_CENTER.x, WorldLayout.height_at(WorldLayout.MIRRORHOLD_CENTER.x, WorldLayout.MIRRORHOLD_CENTER.y), WorldLayout.MIRRORHOLD_CENTER.y)
		mirrorhold.set_script(load("res://scripts/world/mirrorhold.gd"))
		root.add_child(mirrorhold)

		var _door_specs := [
			["OrreryDeepDoor", "res://scenes/dungeons/orrery_deep.tscn", "Orrery Deep", WorldLayout.MIRRORHOLD_CENTER],
			["EmberVaultDoor", "res://scenes/dungeons/ember_vault.tscn", "Ember Vault", WorldLayout.ASHFALL_CENTER],
			["MirrorHollowDoor", "res://scenes/dungeons/mirror_hollow.tscn", "Mirror Hollow", WorldLayout.GLASSFEN_CENTER],
			["IceboundVaultDoor", "res://scenes/dungeons/icebound_vault.tscn", "Icebound Vault", WorldLayout.FROSTFALL_CENTER],
			["TideVaultDoor", "res://scenes/dungeons/tide_vault.tscn", "Tide Vault", WorldLayout.DROWNED_CENTER],
			["StormCathedralDoor", "res://scenes/dungeons/storm_cathedral.tscn", "Storm Cathedral", WorldLayout.THUNDER_CENTER],
			["SunkenRuinDoor", "res://scenes/dungeons/sunken_ruin.tscn", "Sunken Ruin", WorldLayout.VILLAGE3_CENTER],
			["CrownSpireDoor", "res://scenes/dungeons/spire_beacon_puzzle.tscn", "Crown Spire", WorldLayout.SPIRE_CENTER],
			["GlassDeepDoor", "res://scenes/dungeons/glass_deep.tscn", "Glass Deep", WorldLayout.SPIRE_CENTER],
			["OrchardVaultDoor", "res://scenes/dungeons/orchard_vault.tscn", "Orchard Vault", WorldLayout.ORCHARD_CENTER],
			["BrineKilnDoor", "res://scenes/dungeons/brine_kiln.tscn", "Brine Kiln", WorldLayout.TERRACE_CENTER],
			["SeaCaveDoor", "res://scenes/dungeons/sea_cave.tscn", "Sea Cave", WorldLayout.VILLAGE2_CENTER],
			["StarMirrorVaultDoor", "res://scenes/dungeons/star_mirror_vault.tscn", "Star Mirror Vault", WorldLayout.STARFALL_CENTER],
			["BlackglassDeepDoor", "res://scenes/dungeons/blackglass_deep.tscn", "Black Glass Deep", WorldLayout.BLACKGLASS_COVE_CENTER],
		]
		for _ds in _door_specs:
			var _door := (load("res://scenes/world/dungeon_door.tscn") as PackedScene).instantiate()
			_door.name = _ds[0]
			_door.dungeon_scene = _ds[1]
			_door.door_name = "The " + _ds[2]
			var _dc: Vector2 = _ds[3]
			_door.position = Vector3(_dc.x, WorldLayout.height_at(_dc.x, _dc.y), _dc.y)
			root.add_child(_door)