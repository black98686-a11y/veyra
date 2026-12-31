class_name WorldLayout
extends RefCounted
## Single source of truth for the shape of the stage 0 island, "Emberlight Shore".
## Terrain, prop scatter, player spawn, beacon and the menu backdrop all read from here.

const WORLD_SIZE: float = 240.0
const HALF: float = 120.0
const GRID: int = 161
const CELL: float = WORLD_SIZE / float(GRID - 1)

const WATER_LEVEL: float = 0.12

## First beacon ("Aurel's Lantern") sits on the highest plateau, north of the village.
const BEACON_POS: Vector2 = Vector2(-5.0, -28.0)
const BEACON_HEIGHT: float = 13.0
const BEACON_PLATEAU_RADIUS: float = 12.0

## Riverside village ("Emberlight"). Flat terrace so houses and props sit cleanly.
const VILLAGE_CENTER: Vector2 = Vector2(30.0, 18.0)
const VILLAGE_RADIUS: float = 16.0
const VILLAGE_HEIGHT: float = 2.8

## Second village (coastal, with dock/bridge/boat).
const VILLAGE2_CENTER: Vector2 = Vector2(-40.0, 50.0)
const VILLAGE2_HEIGHT: float = 1.5

## Third village (small, inland).
const VILLAGE3_CENTER: Vector2 = Vector2(60.0, -40.0)
const VILLAGE3_HEIGHT: float = 5.0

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

## Sunken Crown Spire: a drowned spire rising from the sea.
const SPIRE_CENTER: Vector2 = Vector2(0.0, 0.0)
const SPIRE_HEIGHT: float = 20.0
const SPIRE_RADIUS: float = 30.0

## Safe path from the spawn area into the Glass Fen.
const GLASSFEN_PATH: Array[Vector2] = [
	Vector2(10.0, 50.0),
	Vector2(5.0, 80.0),
	Vector2(0.0, 105.0),
	Vector2(0.0, 120.0),
]
const ASHFALL_HEIGHT: float = 14.0
const ASHFALL_RADIUS: float = 40.0

## Safe path from the third village into the Ashfall Reach.
const ASHFALL_PATH: Array[Vector2] = [
	Vector2(60.0, -40.0),
	Vector2(40.0, -70.0),
	Vector2(20.0, -95.0),
	Vector2(0.0, -120.0),
]

const SPAWN_POS: Vector2 = Vector2(10.0, 50.0)
const SPAWN_HEIGHT: float = 4.6

## Dirt trail from the spawn rise, through the village, up to the beacon.
const TRAIL: Array[Vector2] = [
	Vector2(10.0, 52.0),
	Vector2(12.0, 42.0),
	Vector2(21.0, 31.0),
	Vector2(30.0, 18.0),
	Vector2(22.0, 8.0),
	Vector2(10.0, -4.0),
	Vector2(0.0, -14.0),
	Vector2(-5.0, -22.0),
]

static var _noise_hills: FastNoiseLite
static var _noise_detail: FastNoiseLite
static var _noise_forest: FastNoiseLite


