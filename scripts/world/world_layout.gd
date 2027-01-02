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

## Safe path from the Saltwind Terraces into Starfall Rise.
const STARFALL_RISE_PATH: Array[Vector2] = [
	Vector2(200.0, -130.0),
	Vector2(120.0, -40.0),
	Vector2(40.0, 20.0),
	Vector2(-40.0, 60.0),
	Vector2(-100.0, 90.0),
]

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


static func _ensure_noise() -> void:
	if _noise_hills != null:
		return
	_noise_hills = FastNoiseLite.new()
	_noise_hills.seed = 7031
	_noise_hills.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise_hills.frequency = 0.0085
	_noise_hills.fractal_octaves = 4
	_noise_hills.fractal_gain = 0.48

	_noise_detail = FastNoiseLite.new()
	_noise_detail.seed = 912
	_noise_detail.noise_type = FastNoiseLite.TYPE_SIMPLEX
	_noise_detail.frequency = 0.045
	_noise_detail.fractal_octaves = 2

	_noise_forest = FastNoiseLite.new()
	_noise_forest.seed = 4421
	_noise_forest.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise_forest.frequency = 0.016
	_noise_forest.fractal_octaves = 2


## Terrain height in metres at world position (x, z). Pure and deterministic.
static func height_at(x: float, z: float) -> float:
	_ensure_noise()
	var r: float = Vector2(x, z).length()
	var mask: float = 1.0 - smoothstep(76.0, 104.0, r)
	var base: float = 3.9 + _noise_hills.get_noise_2d(x, z) * 3.4 + _noise_detail.get_noise_2d(x, z) * 0.65
	var h: float = lerpf(-5.5, base, mask)

	# Broad shoulder under the beacon, then a flat plateau on top.
	var db: float = Vector2(x, z).distance_to(BEACON_POS)
	h += 9.0 * exp(-(db * db) / (2.0 * 19.0 * 19.0)) * mask
	var tb: float = 1.0 - smoothstep(BEACON_PLATEAU_RADIUS, BEACON_PLATEAU_RADIUS + 16.0, db)
	h = lerpf(h, BEACON_HEIGHT, tb)

	# Village terrace.
	var dv: float = Vector2(x, z).distance_to(VILLAGE_CENTER)
	var tv: float = 1.0 - smoothstep(VILLAGE_RADIUS, VILLAGE_RADIUS + 13.0, dv)
	h = lerpf(h, VILLAGE_HEIGHT, tv)

	# Spawn rise.
	var ds: float = Vector2(x, z).distance_to(SPAWN_POS)
	var ts: float = 1.0 - smoothstep(5.0, 16.0, ds)
	h = lerpf(h, SPAWN_HEIGHT, ts)

	# Ashfall highland plateau.
	var da: float = Vector2(x, z).distance_to(ASHFALL_CENTER)
	var ta: float = 1.0 - smoothstep(ASHFALL_RADIUS, ASHFALL_RADIUS + 16.0, da)
	h = lerpf(h, ASHFALL_HEIGHT, ta)

	# Glass Fen shallow marsh.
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

	# Thunder Steppe high plateau.
	var dt: float = Vector2(x, z).distance_to(THUNDER_CENTER)
	var tt: float = 1.0 - smoothstep(THUNDER_RADIUS, THUNDER_RADIUS + 16.0, dt)
	h = lerpf(h, THUNDER_HEIGHT, tt)

	# Sunken Crown Spire plateau.
	var dsp: float = Vector2(x, z).distance_to(SPIRE_CENTER)
	var tsp: float = 1.0 - smoothstep(SPIRE_RADIUS, SPIRE_RADIUS + 16.0, dsp)
	h = lerpf(h, SPIRE_HEIGHT, tsp)

	# Lantern Orchard terraces.
	var dor: float = Vector2(x, z).distance_to(ORCHARD_CENTER)
	var tor: float = 1.0 - smoothstep(ORCHARD_RADIUS, ORCHARD_RADIUS + 16.0, dor)
	h = lerpf(h, ORCHARD_HEIGHT, tor)

	# Saltwind Terraces stepped salt garden.
	var dte: float = Vector2(x, z).distance_to(TERRACE_CENTER)
	var tte: float = 1.0 - smoothstep(TERRACE_RADIUS, TERRACE_RADIUS + 16.0, dte)
	h = lerpf(h, TERRACE_HEIGHT, tte)

	# Hollow Observatory ruined plateau.
	var dobs: float = Vector2(x, z).distance_to(OBSERVATORY_CENTER)
	var tobs: float = 1.0 - smoothstep(OBSERVATORY_RADIUS, OBSERVATORY_RADIUS + 16.0, dobs)
	h = lerpf(h, OBSERVATORY_HEIGHT, tobs)

	# Starfall Rise ruined hilltop.
	var dsr: float = Vector2(x, z).distance_to(STARFALL_RISE_CENTER)
	var tsr: float = 1.0 - smoothstep(STARFALL_RISE_RADIUS, STARFALL_RISE_RADIUS + 16.0, dsr)
	h = lerpf(h, STARFALL_RISE_HEIGHT, tsr)

	# Black glass coast.
	var dbg: float = Vector2(x, z).distance_to(BLACKGLASS_COAST_CENTER)
	var tbg: float = 1.0 - smoothstep(BLACKGLASS_COAST_RADIUS, BLACKGLASS_COAST_RADIUS + 16.0, dbg)
	h = lerpf(h, BLACKGLASS_COAST_HEIGHT, tbg)

	# Amber Reach dry steppe.
	var dam: float = Vector2(x, z).distance_to(AMBER_CENTER)
	var tam: float = 1.0 - smoothstep(AMBER_RADIUS, AMBER_RADIUS + 16.0, dam)
	h = lerpf(h, AMBER_HEIGHT, tam)

	# Sable Moor cold marsh.
	var dsm: float = Vector2(x, z).distance_to(SABLE_CENTER)
	var tsm: float = 1.0 - smoothstep(SABLE_RADIUS, SABLE_RADIUS + 16.0, dsm)
	h = lerpf(h, SABLE_HEIGHT, tsm)

	# Hollow Choir pale limestone hills.
	var dhc: float = Vector2(x, z).distance_to(HOLLOW_CHOIR_CENTER)
	var thc: float = 1.0 - smoothstep(HOLLOW_CHOIR_RADIUS, HOLLOW_CHOIR_RADIUS + 16.0, dhc)
	h = lerpf(h, HOLLOW_CHOIR_HEIGHT, thc)

	# Cinder Dunes hot red sand.
	var dcd: float = Vector2(x, z).distance_to(CINDER_DUNES_CENTER)
	var tcd: float = 1.0 - smoothstep(CINDER_DUNES_RADIUS, CINDER_DUNES_RADIUS + 16.0, dcd)
	h = lerpf(h, CINDER_DUNES_HEIGHT, tcd)

	# Whisper Marsh grey water.
	var dwm: float = Vector2(x, z).distance_to(WHISPER_MARSH_CENTER)
	var twm: float = 1.0 - smoothstep(WHISPER_MARSH_RADIUS, WHISPER_MARSH_RADIUS + 16.0, dwm)
	h = lerpf(h, WHISPER_MARSH_HEIGHT, twm)

	return h


static func height_v(p: Vector2) -> float:
	return height_at(p.x, p.y)


## Signed distance from (x, z) to the trail polyline.
static func trail_distance(x: float, z: float) -> float:
	var p := Vector2(x, z)
	var best: float = 1.0e9
	for i in range(TRAIL.size() - 1):
		var a: Vector2 = TRAIL[i]
		var b: Vector2 = TRAIL[i + 1]
		var ab: Vector2 = b - a
		var t: float = clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best


## 0..1: how much the ground at (x, z) is packed dirt (trail + village plaza).
static func dirt_weight(x: float, z: float) -> float:
	var trail: float = 1.0 - smoothstep(1.5, 3.0, trail_distance(x, z))
	var plaza: float = 1.0 - smoothstep(7.0, 12.0, Vector2(x, z).distance_to(VILLAGE_CENTER))
	return clampf(maxf(trail, plaza), 0.0, 1.0)


## Numeric slope (0 = flat, 1 = vertical) at (x, z).
static func slope_at(x: float, z: float) -> float:
	var e: float = 0.75
	var dx: float = height_at(x + e, z) - height_at(x - e, z)
	var dz: float = height_at(x, z + e) - height_at(x, z - e)
	var n := Vector3(-dx, 2.0 * e, -dz).normalized()
	return 1.0 - n.y


## Ground position for the player at the spawn rise.
static func spawn_point() -> Vector3:
	return Vector3(SPAWN_POS.x, height_at(SPAWN_POS.x, SPAWN_POS.y) + 0.05, SPAWN_POS.y)


## Top of the beacon plateau.
static func beacon_base() -> Vector3:
	return Vector3(BEACON_POS.x, BEACON_HEIGHT, BEACON_POS.y)


## 0..1 forest density noise (used by the scatter and the ambient audio later).
static func forest_density(x: float, z: float) -> float:
	_ensure_noise()
	return _noise_forest.get_noise_2d(x, z)


## Biome index: 0=meadow,1=autumn forest,2=ash ridge,3=salt flats,4=sunken shore,5=ashfall reach,6=glass fen,7=frostfall shelf,8=drowned market,9=thunder steppe,10=sunken crown spire,11=lantern orchard,12=saltwind terraces,13=starfall rise,14=black glass coast,15=amber reach,16=sable moor,17=hollow choir.
static func biome_at(x: float, z: float) -> int:
	_ensure_noise()
	var n: float = _noise_forest.get_noise_2d(x * 0.5, z * 0.5)
	var r: float = Vector2(x, z).length()
	if x > 165.0 and z > 80.0:
		return 13
	if x > 165.0 and z < -80.0:
		return 12
	if Vector2(x, z).distance_to(SABLE_CENTER) < 50.0:
		return 16
	if Vector2(x, z).distance_to(CINDER_DUNES_CENTER) < 50.0:
		return 18
	if Vector2(x, z).distance_to(WHISPER_MARSH_CENTER) < 50.0:
		return 19
	if z < -150.0:
		return 10
	if z < -110.0 and x > 80.0:
		return 11
	if z < -80.0 and x < -80.0:
		return 9
	if z < -80.0:
		return 5
	if x > 150.0 and z > 100.0:
		return 14
	if x < -120.0 and z > 120.0:
		return 15
	if z > 80.0:
		return 6
	if Vector2(x, z).distance_to(HOLLOW_CHOIR_CENTER) < 50.0:
		return 17
	if x > 80.0:
		return 7
	if x < -80.0 and z > 50.0:
		return 13
	if x < -80.0:
		return 8
	if r < 60.0:
		return 0
	if n > 0.3:
		return 1
	if n < -0.3:
		return 2
	if r > 90.0:
		return 4
	return 3


## Height modifier per biome.
static func biome_height_mod(biome: int) -> float:
	match biome:
		0: return 0.0
		1: return 1.2
		2: return 3.5
		3: return -0.5
		4: return -2.0
		5: return 4.0
		6: return -0.5
		7: return 2.0
		8: return -1.0
		9: return 1.0
		10: return 2.0
		11: return 1.5
		12: return 1.8
		13: return 1.5
		14: return 1.0
		15: return 1.0
		16: return -0.5
		17: return 1.2
		18: return 0.5
		19: return -0.5
		_: return 0.0
