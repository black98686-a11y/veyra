class_name RegionBuilder
extends RefCounted
## Per-region placement data: centres, heights, radii and paths.


## Burnt highland north of the shore: "The Ashfall Reach".
const ASHFALL_CENTER: Vector2 = Vector2(0.0, -130.0)
const CINDERHOLD_CENTER: Vector2 = Vector2(0.0, -120.0)

## Mirror marsh south of the shore: "The Glass Fen".
const GLASSFEN_CENTER: Vector2 = Vector2(0.0, 130.0)
const GLASSFEN_HEIGHT: float = 1.0
const GLASSFEN_RADIUS: float = 45.0
const REEDWATER_CENTER: Vector2 = Vector2(0.0, 120.0)

## Frozen coastline east of the shore: "The Frostfall Shelf".
const FROSTFALL_CENTER: Vector2 = Vector2(130.0, 0.0)
const FROSTFALL_HEIGHT: float = 12.0
const FROSTFALL_RADIUS: float = 45.0
const HEARTHSTONE_CENTER: Vector2 = Vector2(120.0, 0.0)

## Safe path from the Glass Fen into the Frostfall Shelf.
const FROSTFALL_PATH: Array[Vector2] = [
	Vector2(0.0, 120.0),
	Vector2(40.0, 90.0),
	Vector2(80.0, 50.0),
	Vector2(110.0, 20.0),
	Vector2(120.0, 0.0),
]

## Half-sunk city district west of the shore: "The Drowned Market".
const DROWNED_CENTER: Vector2 = Vector2(-130.0, 0.0)
const DROWNED_HEIGHT: float = 3.0
const DROWNED_RADIUS: float = 45.0
const SALTGATE_CENTER: Vector2 = Vector2(-120.0, 0.0)

## Safe path from the Frostfall Shelf into the Drowned Market.
const DROWNED_PATH: Array[Vector2] = [
	Vector2(120.0, 0.0),
	Vector2(80.0, 0.0),
	Vector2(40.0, 0.0),
	Vector2(0.0, 0.0),
	Vector2(-40.0, 0.0),
	Vector2(-80.0, 0.0),
	Vector2(-120.0, 0.0),
]

## Wind-swept steppe north-west of the shore: "The Thunder Steppe".
const THUNDER_CENTER: Vector2 = Vector2(-130.0, -130.0)
const THUNDER_HEIGHT: float = 8.0
const THUNDER_RADIUS: float = 45.0
const WINDCALL_CENTER: Vector2 = Vector2(-120.0, -120.0)

## Safe path from the Drowned Market into the Thunder Steppe.
const THUNDER_PATH: Array[Vector2] = [
	Vector2(-120.0, 0.0),
	Vector2(-120.0, -40.0),
	Vector2(-120.0, -80.0),
	Vector2(-120.0, -120.0),
]

## Safe path from the Thunder Steppe into the Sunken Crown Spire.
const SPIRE_PATH: Array[Vector2] = [
	Vector2(-120.0, -120.0),
	Vector2(-80.0, -130.0),
	Vector2(-40.0, -145.0),
	Vector2(0.0, -160.0),
]

## Drowned spire rising from the sea: "The Sunken Crown Spire".
const SPIRE_CENTER: Vector2 = Vector2(0.0, -170.0)
const SPIRE_HEIGHT: float = 18.0
const SPIRE_RADIUS: float = 30.0
const CROWN_CENTER: Vector2 = Vector2(0.0, -160.0)

## Drowned orchard north-east of the spire: "The Lantern Orchard".
const ORCHARD_CENTER: Vector2 = Vector2(130.0, -130.0)
const ORCHARD_HEIGHT: float = 6.0
const ORCHARD_RADIUS: float = 45.0
const FRUITMERE_CENTER: Vector2 = Vector2(120.0, -120.0)

## Safe path from the Sunken Crown Spire into the Lantern Orchard.
const ORCHARD_PATH: Array[Vector2] = [
	Vector2(0.0, -160.0),
	Vector2(40.0, -150.0),
	Vector2(80.0, -140.0),
	Vector2(120.0, -130.0),
]

## Terraced salt garden at the east edge of the map: "The Saltwind Terraces".
const TERRACE_CENTER: Vector2 = Vector2(200.0, -130.0)
const TERRACE_HEIGHT: float = 9.0
const TERRACE_RADIUS: float = 40.0
const BRINEWATCH_CENTER: Vector2 = Vector2(190.0, -120.0)

## Safe path from the Lantern Orchard into the Saltwind Terraces.
const TERRACE_PATH: Array[Vector2] = [
	Vector2(120.0, -130.0),
	Vector2(150.0, -130.0),
	Vector2(180.0, -130.0),
	Vector2(200.0, -130.0),
]

## Ruined observatory south-east of the terraces: "The Hollow Observatory".
const OBSERVATORY_CENTER: Vector2 = Vector2(200.0, 130.0)
const OBSERVATORY_HEIGHT: float = 10.0
const OBSERVATORY_RADIUS: float = 40.0
const STARFALL_CENTER: Vector2 = Vector2(190.0, 120.0)

## Safe path from the Saltwind Terraces into the Hollow Observatory.
const OBSERVATORY_PATH: Array[Vector2] = [
	Vector2(200.0, -130.0),
	Vector2(200.0, -40.0),
	Vector2(200.0, 40.0),
	Vector2(200.0, 130.0),
]

## Ruined hilltop observatory at the west edge: "Starfall Rise".
const STARFALL_RISE_CENTER: Vector2 = Vector2(-100.0, 90.0)
const STARFALL_RISE_HEIGHT: float = 9.0
const STARFALL_RISE_RADIUS: float = 40.0
const MIRRORHOLD_CENTER: Vector2 = Vector2(-90.0, 100.0)

## Black glass coast at the north-east edge: a dark, glassy shoreline.
const BLACKGLASS_COAST_CENTER: Vector2 = Vector2(170.0, 130.0)
const BLACKGLASS_COAST_HEIGHT: float = 6.0
const BLACKGLASS_COAST_RADIUS: float = 40.0
const BLACKGLASS_COVE_CENTER: Vector2 = Vector2(170.0, 130.0)
const BLACKGLASS_COAST_PATH: Array[Vector2] = [
	Vector2(0.0, 130.0),
	Vector2(80.0, 130.0),
	Vector2(170.0, 130.0),
]

## Dry amber steppe at the south-west edge: "The Amber Reach".
const AMBER_CENTER: Vector2 = Vector2(-160.0, 160.0)
const AMBER_HEIGHT: float = 8.0
const AMBER_RADIUS: float = 40.0

## Cold black marsh at the south-east edge: "The Sable Moor".
const SABLE_CENTER: Vector2 = Vector2(60.0, -180.0)
const SABLE_HEIGHT: float = 1.5
const SABLE_RADIUS: float = 40.0
const LOWFEN_CENTER: Vector2 = Vector2(60.0, -180.0)

## Pale limestone hills full of wind-carved arches: "The Hollow Choir".
const HOLLOW_CHOIR_CENTER: Vector2 = Vector2(200.0, 40.0)
const HOLLOW_CHOIR_HEIGHT: float = 7.0
const HOLLOW_CHOIR_RADIUS: float = 40.0
const CHOIRHOLD_CENTER: Vector2 = Vector2(200.0, 40.0)

## Hot red sand dunes south of the shore: "The Cinder Dunes".
const CINDER_DUNES_CENTER: Vector2 = Vector2(-60.0, -240.0)
const CINDER_DUNES_HEIGHT: float = 3.0
const CINDER_DUNES_RADIUS: float = 40.0
const SANDWATCH_CENTER: Vector2 = Vector2(-60.0, -240.0)

## Grey water marsh east of the shore: "The Whisper Marsh".
const WHISPER_MARSH_CENTER: Vector2 = Vector2(90.0, -120.0)
const WHISPER_MARSH_HEIGHT: float = 1.0
const WHISPER_MARSH_RADIUS: float = 40.0

## Steep terraced cliffs: "The Iron Steps".
const IRON_STEPS_CENTER: Vector2 = Vector2(-150.0, 60.0)
const IRON_STEPS_HEIGHT: float = 8.0
const IRON_STEPS_RADIUS: float = 40.0


## Warm terraced beds: "The Ash Garden".
const ASH_GARDEN_CENTER: Vector2 = Vector2(-200.0, 200.0)
const ASH_GARDEN_HEIGHT: float = 6.0
const ASH_GARDEN_RADIUS: float = 40.0


## Shallow green sea: "The Hollow Reef".
const HOLLOW_REEF_CENTER: Vector2 = Vector2(250.0, -60.0)
const HOLLOW_REEF_HEIGHT: float = 2.0
const HOLLOW_REEF_RADIUS: float = 40.0

## Deep autumn forest: "The Russet Wood".
const RUSSET_WOOD_CENTER: Vector2 = Vector2(320.0, 120.0)
const RUSSET_WOOD_HEIGHT: float = 5.0
const RUSSET_WOOD_RADIUS: float = 40.0

## High snow fields: "The White Scarp".
const WHITE_SCARP_CENTER: Vector2 = Vector2(-320.0, -140.0)
const WHITE_SCARP_HEIGHT: float = 12.0
const WHITE_SCARP_RADIUS: float = 40.0

## Flat white salt pans: "The Salt Waste".
const SALT_WASTE_CENTER: Vector2 = Vector2(40.0, 260.0)
const SALT_WASTE_HEIGHT: float = 2.0
const SALT_WASTE_RADIUS: float = 40.0

## Dense bamboo thicket: "The Jade Thicket".
const JADE_THICKET_CENTER: Vector2 = Vector2(300.0, 300.0)
const JADE_THICKET_HEIGHT: float = 6.0
const JADE_THICKET_RADIUS: float = 40.0

## Broken stone city: "The Fallen City".
const FALLEN_CITY_CENTER: Vector2 = Vector2(-460.0, 40.0)
const FALLEN_CITY_HEIGHT: float = 4.0
const FALLEN_CITY_RADIUS: float = 40.0

## Shallow black water fen: "The Glass Fen".
const GLASS_FEN_CENTER: Vector2 = Vector2(520.0, -300.0)
const GLASS_FEN_HEIGHT: float = 1.0
const GLASS_FEN_RADIUS: float = 40.0

## Dry terraced hills: "The Copper Steps".
const COPPER_STEPS_CENTER: Vector2 = Vector2(-120.0, -420.0)
const COPPER_STEPS_HEIGHT: float = 6.0
const COPPER_STEPS_RADIUS: float = 40.0

## Grey basin of hot springs: "The Steam Basin".
const STEAM_BASIN_CENTER: Vector2 = Vector2(140.0, -520.0)
const STEAM_BASIN_HEIGHT: float = 2.0
const STEAM_BASIN_RADIUS: float = 40.0

## Giant mushrooms: "The Spore Wood".
const SPORE_WOOD_CENTER: Vector2 = Vector2(-620.0, -220.0)
const SPORE_WOOD_HEIGHT: float = 4.0
const SPORE_WOOD_RADIUS: float = 40.0

## Drowned coral trench: "The Sunken Steps".
const SUNKEN_STEPS_CENTER: Vector2 = Vector2(250.0, -140.0)
const SUNKEN_STEPS_HEIGHT: float = 2.0
const SUNKEN_STEPS_RADIUS: float = 40.0

## Dry grassland above the trench: "The Saffron Steppe".
const SAFFRON_STEPPE_CENTER: Vector2 = Vector2(250.0, -220.0)
const SAFFRON_STEPPE_HEIGHT: float = 4.0
const SAFFRON_STEPPE_RADIUS: float = 40.0

## Cold stone pit above the steppe: "The Frost Quarry".
const FROST_QUARRY_CENTER: Vector2 = Vector2(250.0, -300.0)
const FROST_QUARRY_HEIGHT: float = 6.0
const FROST_QUARRY_RADIUS: float = 40.0

## White sand desert: "The Glass Desert".
const GLASS_DESERT_CENTER: Vector2 = Vector2(330.0, -260.0)
const GLASS_DESERT_HEIGHT: float = 2.0
const GLASS_DESERT_RADIUS: float = 40.0

## Wet hills with copper leaves: "The Copper Rain Forest".
const COPPER_RAIN_FOREST_CENTER: Vector2 = Vector2(380.0, -200.0)
const COPPER_RAIN_FOREST_HEIGHT: float = 3.0
const COPPER_RAIN_FOREST_RADIUS: float = 40.0

## High dry ground: "The Bone Plateau".
const BONE_PLATEAU_CENTER: Vector2 = Vector2(440.0, -180.0)
const BONE_PLATEAU_HEIGHT: float = 8.0
const BONE_PLATEAU_RADIUS: float = 40.0

## Warm shallow marsh: "The Amber Marsh".
const AMBER_MARSH_CENTER: Vector2 = Vector2(440.0, -260.0)
const AMBER_MARSH_HEIGHT: float = 1.0
const AMBER_MARSH_RADIUS: float = 40.0

## Tall grey cliffs: "The Weeping Cliffs".
const WEEPING_CLIFFS_CENTER: Vector2 = Vector2(300.0, -180.0)
const WEEPING_CLIFFS_HEIGHT: float = 6.0
const WEEPING_CLIFFS_RADIUS: float = 40.0

## Flat dark water: "The Lantern Fens".
const LANTERN_FENS_CENTER: Vector2 = Vector2(300.0, -100.0)
const LANTERN_FENS_HEIGHT: float = 0.5
const LANTERN_FENS_RADIUS: float = 40.0

## Red soil orchard: "The Iron Orchard".
const IRON_ORCHARD_CENTER: Vector2 = Vector2(200.0, -100.0)
const IRON_ORCHARD_HEIGHT: float = 2.0
const IRON_ORCHARD_RADIUS: float = 40.0
