class_name WorldLayout
extends RegionBuilder

const RegionTable = preload("res://scripts/world/region_table.gd")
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

	# Region terrain blending (see RegionTable).
	h = RegionTable.height_blend(h, x, z)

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


## Biome index: 0=meadow,1=autumn forest,2=ash ridge,3=salt flats,4=sunken shore,5=ashfall reach,6=glass fen,7=frostfall shelf,8=drowned market,9=thunder steppe,10=sunken crown spire,11=lantern orchard,12=saltwind terraces,13=starfall rise,14=black glass coast,15=amber reach,16=sable moor,17=hollow choir,18=cinder dunes,19=whisper marsh,20=iron steps.
static func biome_at(x: float, z: float) -> int:
	_ensure_noise()
	var n: float = _noise_forest.get_noise_2d(x * 0.5, z * 0.5)
	var r: float = Vector2(x, z).length()
	if Vector2(x, z).distance_to(RUSSET_WOOD_CENTER) < 50.0:
		return 23
	if Vector2(x, z).distance_to(WHITE_SCARP_CENTER) < 50.0:
		return 24
	if Vector2(x, z).distance_to(SALT_WASTE_CENTER) < 50.0:
		return 25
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
	if Vector2(x, z).distance_to(IRON_STEPS_CENTER) < 50.0:
		return 20
	if Vector2(x, z).distance_to(ASH_GARDEN_CENTER) < 50.0:
		return 21
	if Vector2(x, z).distance_to(HOLLOW_REEF_CENTER) < 50.0:
		return 22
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
		20: return 1.5
		21: return 1.2
		22: return 0.8
		_: return 0.0
