extends RefCounted
## Static helpers for the world layout: spawn point, beacon positions, path, biome lookup.

## Biome index: 0=meadow,1=autumn forest,2=ash ridge,3=salt flats,4=sunken shore,5=ashfall reach,6=glass fen,7=frostfall shelf,8=drowned market.
static func biome_at(x: float, z: float) -> int:
	var r: float = sqrt(x * x + z * z)
	if r < 20.0:
		return 0
	if x > 80.0:
		return 7
	if x < -80.0:
		return 8
	if r < 60.0:
		return 1
	if z > 40.0:
		return 2
	if z < -40.0:
		return 3
	return 4

static func biome_height_mod(biome: int) -> float:
	match biome:
		5: return 14.0
		6: return -2.0
		7: return 2.0
		8: return -1.0
		_: return 0.0

static func height_at(x: float, z: float) -> float:
	var h: float = 0.0
	# Base hills.
	var r: float = sqrt(x * x + z * z)
	h += sin(x * 0.05) * 2.0 + cos(z * 0.07) * 1.5
	h += sin((x + z) * 0.03) * 1.0
	# Ashfall highland.
	var da: float = Vector2(x, z).distance_to(ASHFALL_CENTER)
	var ta: float = 1.0 - smoothstep(ASHFALL_RADIUS, ASHFALL_RADIUS + 16.0, da)
	h = lerpf(h, ASHFALL_HEIGHT, ta)
	# Glass Fen marsh.
	var dg: float = Vector2(x, z).distance_to(GLASSFEN_CENTER)
	var tg: float = 1.0 - smoothstep(GLASSFEN_RADIUS, GLASSFEN_RADIUS + 16.0, dg)
	h = lerpf(h, GLASSFEN_HEIGHT, tg)
	# Frostfall high shelf.
	var df: float = Vector2(x, z).distance_to(FROSTFALL_CENTER)
	var tf: float = 1.0 - smoothstep(FROSTFALL_RADIUS, FROSTFALL_RADIUS + 16.0, df)
	h = lerpf(h, FROSTFALL_HEIGHT, tf)
	# Drowned Market half-sunk district.
	var dd: float = Vector2(x, z).distance_to(DROWNED_CENTER)
	var td: float = 1.0 - smoothstep(DROWNED_RADIUS, DROWNED_RADIUS + 16.0, dd)
	h = lerpf(h, DROWNED_HEIGHT, td)
	return h

const ASHFALL_CENTER: Vector2 = Vector2(0.0, 120.0)
const ASHFALL_HEIGHT: float = 14.0
const ASHFALL_RADIUS: float = 45.0
const CINDERHOLD_CENTER: Vector2 = Vector2(0.0, 110.0)

const GLASSFEN_CENTER: Vector2 = Vector2(0.0, -120.0)
const GLASSFEN_HEIGHT: float = -2.0
const GLASSFEN_RADIUS: float = 45.0
const REEDWATER_CENTER: Vector2 = Vector2(0.0, -110.0)

const FROSTFALL_CENTER: Vector2 = Vector2(130.0, 0.0)
const FROSTFALL_HEIGHT: float = 2.0
const FROSTFALL_RADIUS: float = 45.0
const HEARTHSTONE_CENTER: Vector2 = Vector2(120.0, 0.0)

const DROWNED_CENTER: Vector2 = Vector2(-130.0, 0.0)
const DROWNED_HEIGHT: float = 3.0
const DROWNED_RADIUS: float = 45.0
const SALTGATE_CENTER: Vector2 = Vector2(-120.0, 0.0)

const VILLAGE_CENTER: Vector2 = Vector2(0.0, 0.0)
const VILLAGE2_CENTER: Vector2 = Vector2(60.0, -60.0)
const VILLAGE3_CENTER: Vector2 = Vector2(-60.0, 40.0)

static func spawn_point() -> Vector3:
	return Vector3(10.0, height_at(10.0, 50.0) + 1.0, 50.0)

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

## Safe path from the Glass Fen into the Frostfall Shelf.
const FROSTFALL_PATH: Array[Vector2] = [
	Vector2(0.0, -110.0),
	Vector2(20.0, -80.0),
	Vector2(40.0, -40.0),
	Vector2(60.0, -20.0),
	Vector2(80.0, 0.0),
	Vector2(100.0, 0.0),
	Vector2(120.0, 0.0),
]

## Safe path from the Ashfall Reach into the Glass Fen.
const FEN_PATH: Array[Vector2] = [
	Vector2(0.0, 100.0),
	Vector2(0.0, 60.0),
	Vector2(0.0, 20.0),
	Vector2(0.0, -20.0),
	Vector2(0.0, -60.0),
	Vector2(0.0, -100.0),
]

## Safe path from the third village into the Ashfall Reach.
const ASHFALL_PATH: Array[Vector2] = [
	Vector2(-60.0, 40.0),
	Vector2(-40.0, 60.0),
	Vector2(-20.0, 80.0),
	Vector2(0.0, 100.0),
]