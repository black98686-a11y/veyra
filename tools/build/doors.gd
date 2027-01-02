extends RefCounted
class_name BuildDoors


static func build(root: Node3D) -> void:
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
			["AmberDeepDoor", "res://scenes/dungeons/amber_deep.tscn", "Amber Deep", WorldLayout.AMBER_CENTER],
			["BellHollowDoor", "res://scenes/dungeons/bell_hollow.tscn", "Bell Hollow", WorldLayout.LOWFEN_CENTER],
			["SilentNaveDoor", "res://scenes/dungeons/silent_nave.tscn", "Silent Nave", WorldLayout.CHOIRHOLD_CENTER],
			["KilnGateDoor", "res://scenes/dungeons/glass_kiln.tscn", "Glass Kiln", WorldLayout.CINDER_DUNES_CENTER],
			["SinkGateDoor", "res://scenes/dungeons/reedwater_sink.tscn", "Reedwater Sink", WorldLayout.WHISPER_MARSH_CENTER],
			["ShaftGateDoor", "res://scenes/dungeons/ironshaft_deep.tscn", "Ironshaft Deep", WorldLayout.IRON_STEPS_CENTER],
			["ConservatoryGateDoor", "res://scenes/dungeons/cinder_conservatory.tscn", "Cinder Conservatory", WorldLayout.ASH_GARDEN_CENTER],
			["ReefGateDoor", "res://scenes/dungeons/coral_labyrinth.tscn", "Coral Labyrinth", WorldLayout.HOLLOW_REEF_CENTER],
			["WarrenGateDoor", "res://scenes/dungeons/rootfall_warren.tscn", "Rootfall Warren", WorldLayout.RUSSET_WOOD_CENTER],
			["GlazeGateDoor", "res://scenes/dungeons/glaze_hollow.tscn", "Glaze Hollow", WorldLayout.WHITE_SCARP_CENTER],
			["BrineGateDoor", "res://scenes/dungeons/brine_vault.tscn", "Brine Vault", WorldLayout.SALT_WASTE_CENTER],
			["ThicketGateDoor", "res://scenes/dungeons/root_cage.tscn", "Root Cage", WorldLayout.JADE_THICKET_CENTER],
			["CryptGateDoor", "res://scenes/dungeons/drowned_crypt.tscn", "Drowned Crypt", WorldLayout.FALLEN_CITY_CENTER],
			["FenGateDoor", "res://scenes/dungeons/fen_vault.tscn", "Fen Vault", WorldLayout.GLASS_FEN_CENTER],
			["MineGateDoor", "res://scenes/dungeons/copper_mine.tscn", "Copper Mine", WorldLayout.COPPER_STEPS_CENTER],
			["VentGateDoor", "res://scenes/dungeons/boiling_deep.tscn", "Boiling Deep", WorldLayout.STEAM_BASIN_CENTER],
			["MycelGateDoor", "res://scenes/dungeons/mycel_vault.tscn", "Mycel Vault", WorldLayout.SPORE_WOOD_CENTER],
			["TrenchGateDoor", "res://scenes/dungeons/sunken_steps_dungeon.tscn", "Sunken Steps", WorldLayout.SUNKEN_STEPS_CENTER],
			["MillGateDoor", "res://scenes/dungeons/dust_mill_dungeon.tscn", "Dust Mill", WorldLayout.SAFFRON_STEPPE_CENTER],
			["IceGateDoor", "res://scenes/dungeons/ice_vault_dungeon.tscn", "Ice Vault", WorldLayout.FROST_QUARRY_CENTER],
			["WellGateDoor", "res://scenes/dungeons/mirror_well_dungeon.tscn", "Mirror Well", WorldLayout.GLASS_DESERT_CENTER],
			["HollowGateDoor", "res://scenes/dungeons/copper_hollow_dungeon.tscn", "Copper Hollow", WorldLayout.COPPER_RAIN_FOREST_CENTER],
			["StairGateDoor", "res://scenes/dungeons/white_stair_dungeon.tscn", "White Stair", WorldLayout.BONE_PLATEAU_CENTER],
			["PoolGateDoor", "res://scenes/dungeons/amber_pool_dungeon.tscn", "Amber Pool", WorldLayout.AMBER_MARSH_CENTER],
			["CliffGateDoor", "res://scenes/dungeons/grey_stairwell_dungeon.tscn", "Grey Stairwell", WorldLayout.WEEPING_CLIFFS_CENTER],
			["FenGateDoor", "res://scenes/dungeons/lantern_deep_dungeon.tscn", "Lantern Deep", WorldLayout.LANTERN_FENS_CENTER],
			["OrchardGateDoor", "res://scenes/dungeons/rust_cellar_dungeon.tscn", "Rust Cellar", WorldLayout.IRON_ORCHARD_CENTER],
		]
		for _ds in _door_specs:
			var _door := (load("res://scenes/world/dungeon_door.tscn") as PackedScene).instantiate()
			_door.name = _ds[0]
			_door.dungeon_scene = _ds[1]
			_door.door_name = "The " + _ds[2]
			var _dc: Vector2 = _ds[3]
			_door.position = Vector3(_dc.x, WorldLayout.height_at(_dc.x, _dc.y), _dc.y)
			root.add_child(_door)
