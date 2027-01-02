class_name RegionTable
extends RefCounted
## Plain list of region entries used by WorldLayout for terrain height blending.

static var REGIONS: Array[Dictionary] = [
	{"name": "AshfallReach", "center": Vector2(0.0, -130.0), "radius": 40.0, "height": 14.0, "biome": 5},
	{"name": "GlassFen", "center": Vector2(0.0, 130.0), "radius": 45.0, "height": 1.0, "biome": 6},
	{"name": "FrostfallShelf", "center": Vector2(130.0, 0.0), "radius": 45.0, "height": 12.0, "biome": 7},
	{"name": "DrownedMarket", "center": Vector2(-130.0, 0.0), "radius": 45.0, "height": 3.0, "biome": 8},
	{"name": "ThunderSteppe", "center": Vector2(-130.0, -130.0), "radius": 45.0, "height": 8.0, "biome": 9},
	{"name": "SunkenCrownSpire", "center": Vector2(0.0, -170.0), "radius": 30.0, "height": 18.0, "biome": 10},
	{"name": "LanternOrchard", "center": Vector2(130.0, -130.0), "radius": 45.0, "height": 6.0, "biome": 11},
	{"name": "SaltwindTerraces", "center": Vector2(200.0, -130.0), "radius": 40.0, "height": 9.0, "biome": 12},
	{"name": "HollowObservatory", "center": Vector2(200.0, 130.0), "radius": 40.0, "height": 10.0, "biome": 13},
	{"name": "StarfallRise", "center": Vector2(-100.0, 90.0), "radius": 40.0, "height": 9.0, "biome": 13},
	{"name": "BlackglassCoast", "center": Vector2(170.0, 130.0), "radius": 40.0, "height": 6.0, "biome": 14},
	{"name": "AmberReach", "center": Vector2(-160.0, 160.0), "radius": 40.0, "height": 8.0, "biome": 15},
	{"name": "SableMoor", "center": Vector2(60.0, -180.0), "radius": 40.0, "height": 1.5, "biome": 16},
	{"name": "HollowChoir", "center": Vector2(200.0, 40.0), "radius": 40.0, "height": 7.0, "biome": 17},
	{"name": "CinderDunes", "center": Vector2(-60.0, -240.0), "radius": 40.0, "height": 3.0, "biome": 18},
	{"name": "WhisperMarsh", "center": Vector2(90.0, -120.0), "radius": 40.0, "height": 1.0, "biome": 19},
	{"name": "IronSteps", "center": Vector2(-150.0, 60.0), "radius": 40.0, "height": 8.0, "biome": 20},
	{"name": "AshGarden", "center": Vector2(-200.0, 200.0), "radius": 40.0, "height": 6.0, "biome": 21},
	{"name": "HollowReef", "center": Vector2(250.0, -60.0), "radius": 40.0, "height": 2.0, "biome": 22},
	{"name": "RussetWood", "center": Vector2(320.0, 120.0), "radius": 40.0, "height": 5.0, "biome": 23},
	{"name": "WhiteScarp", "center": Vector2(-320.0, -140.0), "radius": 40.0, "height": 12.0, "biome": 24},
	{"name": "SaltWaste", "center": Vector2(40.0, 260.0), "radius": 40.0, "height": 2.0, "biome": 25},
	{"name": "JadeThicket", "center": Vector2(300.0, 300.0), "radius": 40.0, "height": 6.0, "biome": 26},
	{"name": "FallenCity", "center": Vector2(-460.0, 40.0), "radius": 40.0, "height": 4.0, "biome": 27},
	{"name": "GlassFen", "center": Vector2(520.0, -300.0), "radius": 40.0, "height": 1.0, "biome": 28},
	{"name": "CopperSteps", "center": Vector2(-120.0, -420.0), "radius": 40.0, "height": 6.0, "biome": 29},
	{"name": "SteamBasin", "center": Vector2(140.0, -520.0), "radius": 40.0, "height": 2.0, "biome": 30},
	{"name": "SporeWood", "center": Vector2(-620.0, -220.0), "radius": 40.0, "height": 4.0, "biome": 31},
	{"name": "SunkenSteps", "center": Vector2(250.0, -140.0), "radius": 40.0, "height": 2.0, "biome": 32},
	{"name": "SaffronSteppe", "center": Vector2(250.0, -220.0), "radius": 40.0, "height": 4.0, "biome": 33},
	{"name": "FrostQuarry", "center": Vector2(250.0, -300.0), "radius": 40.0, "height": 6.0, "biome": 34},
	{"name": "GlassDesert", "center": Vector2(330.0, -260.0), "radius": 40.0, "height": 2.0, "biome": 35},
	{"name": "CopperRainForest", "center": Vector2(380.0, -200.0), "radius": 40.0, "height": 3.0, "biome": 36},
	{"name": "BonePlateau", "center": Vector2(440.0, -180.0), "radius": 40.0, "height": 8.0, "biome": 37},
	{"name": "AmberMarsh", "center": Vector2(440.0, -260.0), "radius": 40.0, "height": 1.0, "biome": 38},
	{"name": "WeepingCliffs", "center": Vector2(300.0, -180.0), "radius": 40.0, "height": 6.0, "biome": 39},
	{"name": "LanternFens", "center": Vector2(300.0, -100.0), "radius": 40.0, "height": 0.5, "biome": 40},
	{"name": "IronOrchard", "center": Vector2(200.0, -100.0), "radius": 40.0, "height": 2.0, "biome": 41},
]

static func height_blend(h: float, x: float, z: float) -> float:
	var result := h
	for entry in REGIONS:
		var d: float = Vector2(x, z).distance_to(entry["center"])
		var t: float = 1.0 - smoothstep(entry["radius"], entry["radius"] + 16.0, d)
		result = lerpf(result, entry["height"], t)
	return result
