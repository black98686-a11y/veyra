class_name WorldBuilder
extends Node3D
## Populates Emberlight Shore with trees, rocks, undergrowth, the village and the trail camp.
## Everything is placed deterministically from WorldLayout, using MultiMeshes for the
## hundreds of scattered Kenney Nature Kit models and single instances for landmarks.

const NATURE_DIR: String = "res://assets/thirdparty/kenney_nature_kit/models/gltf_format/"
const TOWN_DIR: String = "res://assets/thirdparty/kenney_fantasy_town_kit/models/glb_format/"
const SEED: int = 20261230

const TREE_COUNT: int = 390
const ROCK_COUNT: int = 120
const PLANT_COUNT: int = 1000
const MUSHROOM_COUNT: int = 80
const LOG_COUNT: int = 36

var stats: Dictionary = {}

var _rng := RandomNumberGenerator.new()
var _mesh_cache: Dictionary = {}
var _village_body: StaticBody3D


func _ready() -> void:
	build()


func build() -> void:
	if get_child_count() > 0:
		return
	_rng.seed = SEED
	stats = {}
	_build_forest()
	_build_rocks()
	_build_undergrowth()
	_build_village()
	_build_trail_camp()


# ---------------------------------------------------------------- forest ----

func _build_forest() -> void:
	var autumn: Array[String] = ["tree_oak_fall", "tree_default_fall", "tree_detailed_fall", "tree_fat_fall", "tree_simple_fall", "tree_tall_fall", "tree_thin_fall", "tree_plateau_fall"]
	var green: Array[String] = ["tree_oak", "tree_default", "tree_detailed", "tree_simple", "tree_fat", "tree_tall", "tree_thin", "tree_small", "tree_oak_dark", "tree_default_dark"]
	var pine: Array[String] = ["tree_pineTallA", "tree_pineTallB", "tree_pineTallC", "tree_pineTallD", "tree_pineDefaultA", "tree_pineDefaultB", "tree_pineRoundB", "tree_pineSmallB"]

	var placements: Dictionary = {}
	var colliders: Array = []
	var placed: int = 0
	var attempts: int = 0
	while placed < TREE_COUNT and attempts < 9000:
		attempts += 1
		var x: float = _rng.randf_range(-106.0, 106.0)
		var z: float = _rng.randf_range(-106.0, 106.0)
		if not _tree_spot_ok(x, z):
			continue
		var h: float = WorldLayout.height_at(x, z)
		var density: float = WorldLayout.forest_density(x, z)
		if density < -0.22 and _rng.randf() < 0.85:
			continue  # open meadows and meadows around the trail

		var species_list: Array[String]
		if h > 12.4 or density > 0.44:
			species_list = pine
		elif _rng.randf() < 0.58:
			species_list = autumn
		else:
			species_list = green
		var species: String = species_list[_rng.randi() % species_list.size()]
		var s: float = _rng.randf_range(0.95, 1.6)
		if density > 0.3:
			s *= 1.12
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * _rng.randf_range(0.92, 1.1), s))
		if not placements.has(species):
			placements[species] = []
		(placements[species] as Array).append(Transform3D(basis, Vector3(x, h - 0.04, z)))
		colliders.append([Vector3(x, h, z), 0.26 * s, 4.5 * s])
		placed += 1

	for species in placements:
		_add_multimesh("Trees/" + String(species), NATURE_DIR + String(species) + ".glb", placements[species], true)
	_add_cylinder_colliders("TreeColliders", colliders)
	stats["trees"] = placed


func _tree_spot_ok(x: float, z: float) -> bool:
	var h: float = WorldLayout.height_at(x, z)
	if h < WorldLayout.WATER_LEVEL + 1.4 or h > 21.5:
		return false
	if WorldLayout.slope_at(x, z) > 0.34:
		return false
	var p := Vector2(x, z)
	if p.distance_to(WorldLayout.VILLAGE_CENTER) < WorldLayout.VILLAGE_RADIUS + 3.0:
		return false
	if p.distance_to(WorldLayout.BEACON_POS) < WorldLayout.BEACON_PLATEAU_RADIUS + 3.5:
		return false
	if p.distance_to(WorldLayout.SPAWN_POS) < 7.0:
		return false
	if WorldLayout.trail_distance(x, z) < 3.6:
		return false
	return true


# ----------------------------------------------------------------- rocks ----

func _build_rocks() -> void:
	var kinds: Array[String] = ["rock_largeA", "rock_largeB", "rock_largeC", "rock_largeD", "rock_largeE", "rock_largeF", "rock_tallA", "rock_tallC", "rock_tallE", "rock_tallG", "stone_largeA", "stone_largeB", "stone_largeD", "stone_tallB"]
	var placements: Dictionary = {}
	var colliders: Array = []
	var placed: int = 0
	var attempts: int = 0
	while placed < ROCK_COUNT and attempts < 5000:
		attempts += 1
		var x: float = _rng.randf_range(-102.0, 102.0)
		var z: float = _rng.randf_range(-102.0, 102.0)
		var h: float = WorldLayout.height_at(x, z)
		if h < 0.2 or h > 22.0:
			continue
		var p := Vector2(x, z)
		if p.distance_to(WorldLayout.VILLAGE_CENTER) < 8.0:
			continue
		if p.distance_to(WorldLayout.BEACON_POS) < 9.0:
			continue
		if p.distance_to(WorldLayout.SPAWN_POS) < 4.0:
			continue
		if WorldLayout.trail_distance(x, z) < 2.6:
			continue
		var slope: float = WorldLayout.slope_at(x, z)
		# Rocks like the shore, the hills and the steep ground.
		var shore: float = 1.0 - smoothstep(0.3, 1.8, h)
		var chance: float = 0.16 + shore * 0.6 + smoothstep(0.12, 0.35, slope) * 0.5
		if _rng.randf() > chance:
			continue
		var kind: String = kinds[_rng.randi() % kinds.size()]
		var s: float = _rng.randf_range(0.9, 2.3)
		if shore > 0.5:
			s *= 1.15
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(s, s * _rng.randf_range(0.8, 1.15), s))
		if not placements.has(kind):
			placements[kind] = []
		(placements[kind] as Array).append(Transform3D(basis, Vector3(x, h - 0.25 * s, z)))
		if kind.begins_with("rock_large") or kind.begins_with("stone_large"):
			colliders.append([Vector3(x, h + 0.2, z), 0.55 * s, 2.0 * s])
		placed += 1

	for kind in placements:
		_add_multimesh("Rocks/" + String(kind), NATURE_DIR + String(kind) + ".glb", placements[kind], true)
	_add_cylinder_colliders("RockColliders", colliders)
	stats["rocks"] = placed


# ------------------------------------------------------------ undergrowth ----

func _build_undergrowth() -> void:
	var plants: Array[String] = ["grass", "grass_large", "grass_leafs", "grass_leafsLarge", "plant_bush", "plant_bushSmall", "plant_bushDetailed", "flower_yellowA", "flower_yellowB", "flower_purpleA", "flower_redA", "plant_flatShort", "plant_flatTall"]
	var placements: Dictionary = {}
	var placed: int = 0
	var attempts: int = 0
	while placed < PLANT_COUNT and attempts < 12000:
		attempts += 1
		var x: float = _rng.randf_range(-104.0, 104.0)
		var z: float = _rng.randf_range(-104.0, 104.0)
		var h: float = WorldLayout.height_at(x, z)
		if h < WorldLayout.WATER_LEVEL + 1.0 or h > 22.0:
			continue
		if WorldLayout.slope_at(x, z) > 0.3:
			continue
		if WorldLayout.dirt_weight(x, z) > 0.25:
			continue
		var p := Vector2(x, z)
		if p.distance_to(WorldLayout.VILLAGE_CENTER) < 7.5:
			continue
		if p.distance_to(WorldLayout.BEACON_POS) < 7.5:
			continue
		var kind: String = plants[_rng.randi() % plants.size()]
		var s: float = _rng.randf_range(0.9, 1.9)
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(s, s, s))
		if not placements.has(kind):
			placements[kind] = []
		(placements[kind] as Array).append(Transform3D(basis, Vector3(x, h - 0.03, z)))
		placed += 1
	for kind in placements:
		_add_multimesh("Plants/" + String(kind), NATURE_DIR + String(kind) + ".glb", placements[kind], false)

	var mushrooms: Array[String] = ["mushroom_red", "mushroom_redGroup", "mushroom_redTall", "mushroom_tan", "mushroom_tanGroup", "mushroom_tanTall"]
	var mushroom_placements: Dictionary = {}
	var mushrooms_placed: int = 0
	attempts = 0
	while mushrooms_placed < MUSHROOM_COUNT and attempts < 5000:
		attempts += 1
		var x: float = _rng.randf_range(-104.0, 104.0)
		var z: float = _rng.randf_range(-104.0, 104.0)
		var h: float = WorldLayout.height_at(x, z)
		if h < WorldLayout.WATER_LEVEL + 1.6 or h > 22.0:
			continue
		if WorldLayout.forest_density(x, z) < 0.02:
			continue
		if WorldLayout.dirt_weight(x, z) > 0.2 or WorldLayout.slope_at(x, z) > 0.3:
			continue
		var kind: String = mushrooms[_rng.randi() % mushrooms.size()]
		var s: float = _rng.randf_range(1.0, 2.0)
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(s, s, s))
		if not mushroom_placements.has(kind):
			mushroom_placements[kind] = []
		(mushroom_placements[kind] as Array).append(Transform3D(basis, Vector3(x, h - 0.02, z)))
		mushrooms_placed += 1
	for kind in mushroom_placements:
		_add_multimesh("Mushrooms/" + String(kind), NATURE_DIR + String(kind) + ".glb", mushroom_placements[kind], false)
	stats["plants"] = placed
	stats["mushrooms"] = mushrooms_placed

	var logs: Array[String] = ["log", "log_large", "stump_round", "stump_old", "stump_roundDetailed"]
	var log_placements: Dictionary = {}
	var logs_placed: int = 0
	attempts = 0
	while logs_placed < LOG_COUNT and attempts < 3000:
		attempts += 1
		var x: float = _rng.randf_range(-100.0, 100.0)
		var z: float = _rng.randf_range(-100.0, 100.0)
		var h: float = WorldLayout.height_at(x, z)
		if h < WorldLayout.WATER_LEVEL + 1.5 or h > 21.0:
			continue
		if WorldLayout.forest_density(x, z) < -0.05:
			continue
		if WorldLayout.dirt_weight(x, z) > 0.2 or WorldLayout.slope_at(x, z) > 0.28:
			continue
		var kind: String = logs[_rng.randi() % logs.size()]
		var s: float = _rng.randf_range(1.2, 2.0)
		var basis := Basis(Vector3.UP, _rng.randf_range(0.0, TAU)).scaled(Vector3(s, s, s))
		if not log_placements.has(kind):
			log_placements[kind] = []
		(log_placements[kind] as Array).append(Transform3D(basis, Vector3(x, h, z)))
		logs_placed += 1
	for kind in log_placements:
		_add_multimesh("Logs/" + String(kind), NATURE_DIR + String(kind) + ".glb", log_placements[kind], true)
	stats["logs"] = logs_placed


# --------------------------------------------------------------- village ----

func _build_village() -> void:
	var c := WorldLayout.VILLAGE_CENTER
	var y: float = WorldLayout.VILLAGE_HEIGHT
	_village_body = StaticBody3D.new()
	_village_body.name = "VillageColliders"
	add_child(_village_body)

	# Fountain in the middle of the village square.
	_place_prop("Fountain", TOWN_DIR + "fountain-round.glb", Vector3(c.x, y, c.y), 1.9, 20.0)
	_add_cylinder_collider(Vector3(c.x, y + 0.35, c.y), 1.85, 0.9)

	# Windmill on the north-east edge.
	var wm_pos := Vector3(c.x + 11.2, y, c.y - 9.4)
	_place_prop("Windmill", TOWN_DIR + "windmill.glb", wm_pos + Vector3(0.0, 1.56 * 1.75, 0.0), 1.75, -25.0)
	_add_cylinder_collider(wm_pos + Vector3(0.0, 2.0, 0.0), 1.0, 4.0)

	# Market stalls and a cart.
	_place_prop("StallA", TOWN_DIR + "stall.glb", Vector3(c.x - 4.6, y, c.y + 3.6), 2.1, 35.0)
	_place_prop("StallB", TOWN_DIR + "stall.glb", Vector3(c.x + 4.9, y, c.y - 3.8), 2.1, -125.0)
	_place_prop("Cart", TOWN_DIR + "cart.glb", Vector3(c.x - 7.4, y, c.y - 4.2), 1.9, 65.0)
	_add_box_collider(Vector3(c.x - 4.6, y + 0.5, c.y + 3.6), Vector3(1.2, 1.0, 2.0), 35.0)
	_add_box_collider(Vector3(c.x + 4.9, y + 0.5, c.y - 3.8), Vector3(1.2, 1.0, 2.0), -125.0)
	_add_box_collider(Vector3(c.x - 7.4, y + 0.5, c.y - 4.2), Vector3(1.2, 0.9, 2.4), 65.0)

	# Cottages assembled from the modular Fantasy Town Kit walls and roofs.
	_build_cottages(c, y)

	# Lantern posts around the square.
	var ring: int = 8
	for i in ring:
		var angle: float = TAU * float(i) / float(ring) + 0.35
		var lp := Vector3(c.x + cos(angle) * 7.2, y, c.y + sin(angle) * 7.2)
		_add_lantern(lp, 1.15)

	# Village trees (tall, bright, at the plaza corners).
	var town_trees: Array = [
		[Vector3(c.x - 11.0, y, c.y + 7.5), 1.9],
		[Vector3(c.x + 2.0, y, c.y + 10.6), 1.7],
		[Vector3(c.x + 10.8, y, c.y + 4.2), 1.8],
		[Vector3(c.x - 2.2, y, c.y - 11.4), 1.6],
	]
	for entry in town_trees:
		var tp: Vector3 = entry[0]
		_place_prop("TownTree", TOWN_DIR + "tree-high.glb", Vector3(tp.x, WorldLayout.height_at(tp.x, tp.z), tp.z), float(entry[1]), _rng.randf_range(0.0, 360.0))
		_add_cylinder_collider(Vector3(tp.x, y + 2.0, tp.z), 0.4, 3.0)

	# Fences along the south entrance with a gap for the trail.
	var fence_angles: Array[float] = [-150.0, -130.0, -110.0, -70.0, -50.0, -30.0]
	for deg in fence_angles:
		var a: float = deg_to_rad(deg)
		var fp := Vector3(c.x + cos(a) * 12.2, 0.0, c.y + sin(a) * 12.2)
		fp.y = WorldLayout.height_at(fp.x, fp.z)
		var fence: Node3D = _place_prop("Fence", TOWN_DIR + "fence.glb", fp, 2.4, rad_to_deg(-a) + 90.0)
		var mirror: Node3D = _place_prop("Fence", TOWN_DIR + "fence.glb", fp, 2.4, rad_to_deg(-a) + 270.0)
		fence.position.x += cos(a + PI * 0.5) * 0.6
		mirror.position.x -= cos(a + PI * 0.5) * 0.6


## Builds a small cottage from the Fantasy Town Kit's 1 m modular wall and roof pieces.
func _build_cottages(c: Vector2, y: float) -> void:
	var houses: Array = [
		{"offset": Vector2(-11.5, -1.5), "rot": 90.0, "w": 4, "d": 3, "style": "plaster"},
		{"offset": Vector2(-1.2, -10.4), "rot": 180.0, "w": 4, "d": 3, "style": "wood"},
		{"offset": Vector2(9.6, -6.6), "rot": -115.0, "w": 3, "d": 4, "style": "plaster"},
		{"offset": Vector2(11.4, 6.2), "rot": 150.0, "w": 4, "d": 3, "style": "wood"},
		{"offset": Vector2(-3.6, 9.8), "rot": 15.0, "w": 3, "d": 3, "style": "plaster"},
	]
	for spec in houses:
		var off: Vector2 = spec["offset"]
		var px: float = c.x + off.x
		var pz: float = c.y + off.y
		var root := Node3D.new()
		root.name = "Cottage"
		root.position = Vector3(px, WorldLayout.height_at(px, pz) - 0.08, pz)
		root.rotation.y = deg_to_rad(float(spec["rot"]))
		root.scale = Vector3.ONE * CottageKit.UNIT
		add_child(root)
		_cottage_pieces(root, int(spec["w"]), int(spec["d"]), String(spec["style"]))
		# Simple box collider for the whole house.
		var hw: float = float(spec["w"]) * CottageKit.UNIT * 0.5
		var hd: float = float(spec["d"]) * CottageKit.UNIT * 0.5
		_add_box_collider(root.position + Vector3(0.0, 2.2, 0.0), Vector3(hw * 2.0, 4.4, hd * 2.0), float(spec["rot"]))


func _cottage_pieces(root: Node3D, w: int, d: int, style: String) -> void:
	for piece in CottageKit.build(w, d, style):
		var mesh: Mesh = piece["mesh"]
		if mesh == null:
			continue
		var mi := MeshInstance3D.new()
		mi.mesh = mesh
		mi.transform = piece["transform"]
		root.add_child(mi)


# ------------------------------------------------------------- trail camp ----

func _build_trail_camp() -> void:
	var s := WorldLayout.SPAWN_POS
	var sy: float = WorldLayout.SPAWN_HEIGHT
	# The lantern-bearer's camp on the spawn rise.
	_place_prop("Campfire", NATURE_DIR + "campfire_stones.glb", Vector3(s.x - 2.8, sy, s.y + 4.2), 1.5, 0.0)
	_place_prop("CampfireLogs", NATURE_DIR + "campfire_logs.glb", Vector3(s.x - 2.8, sy + 0.12, s.y + 4.2), 1.4, 25.0)
	_place_prop("TentA", NATURE_DIR + "tent_smallClosed.glb", Vector3(s.x - 5.8, sy, s.y + 8.0), 2.1, 70.0)
	_place_prop("TentB", NATURE_DIR + "tent_detailedClosed.glb", Vector3(s.x + 3.8, sy, s.y + 8.6), 2.0, -40.0)
	_place_prop("LogSeat", NATURE_DIR + "log.glb", Vector3(s.x - 0.6, sy, s.y + 5.6), 2.0, 30.0)
	_place_prop("Sign", NATURE_DIR + "sign.glb", Vector3(s.x + 1.8, sy, s.y - 2.6), 1.5, 200.0)
	_add_cylinder_collider(Vector3(s.x - 2.8, sy + 0.4, s.y + 4.2), 0.8, 0.8)

	var fire := OmniLight3D.new()
	fire.name = "CampfireLight"
	fire.light_color = Color(1.0, 0.58, 0.26)
	fire.light_energy = 2.2
	fire.omni_range = 11.0
	fire.omni_attenuation = 1.5
	fire.position = Vector3(s.x - 2.8, sy + 0.9, s.y + 4.2)
	fire.set_script(load("res://scripts/world/lantern_glow.gd"))
	add_child(fire)

	# Lantern posts along the trail between the village, the camp and the beacon hill.
	var trail_spots: Array[Vector2] = [Vector2(12.4, 41.0), Vector2(21.4, 30.4), Vector2(24.0, 9.4), Vector2(10.6, -3.6), Vector2(0.4, -13.4), Vector2(-4.2, -17.2)]
	for spot in trail_spots:
		var tx: float = spot.x
		var tz: float = spot.y
		_add_lantern(Vector3(tx, WorldLayout.height_at(tx, tz), tz), 1.2)


# ---------------------------------------------------------------- helpers ----

func _add_lantern(pos: Vector3, s: float) -> void:
	var post: Node3D = _place_prop("Lantern", TOWN_DIR + "lantern.glb", pos, s, _rng.randf_range(0.0, 360.0))
	if post == null:
		return
	var light := OmniLight3D.new()
	light.name = "LanternLight"
	light.light_color = Color(1.0, 0.66, 0.36)
	light.light_energy = 1.5
	light.omni_range = 10.5
	light.omni_attenuation = 1.4
	light.position = Vector3(0.0, 1.62 * s, 0.0)
	light.set_script(load("res://scripts/world/lantern_glow.gd"))
	post.add_child(light)


func _place_prop(node_name: String, path: String, pos: Vector3, scale_factor: float, rot_deg: float) -> Node3D:
	if not ResourceLoader.exists(path):
		push_warning("WorldBuilder: missing model %s (run scripts/fetch_assets.sh)" % path)
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	var node := packed.instantiate() as Node3D
	if node == null:
		return null
	node.name = node_name
	node.position = pos
	node.rotation.y = deg_to_rad(rot_deg)
	node.scale = Vector3.ONE * scale_factor
	add_child(node)
	return node


func _add_multimesh(node_name: String, path: String, transforms: Array, cast_shadow: bool) -> void:
	var info := _mesh_info(path)
	if info.is_empty():
		return
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = info["mesh"]
	mm.instance_count = transforms.size()
	var local: Transform3D = info["transform"]
	for i in transforms.size():
		mm.set_instance_transform(i, (transforms[i] as Transform3D) * local)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _mesh_info(path: String) -> Dictionary:
	if _mesh_cache.has(path):
		return _mesh_cache[path]
	var result: Dictionary = {}
	if ResourceLoader.exists(path):
		var packed := load(path) as PackedScene
		if packed != null:
			var inst := packed.instantiate()
			var found := _find_mesh_instance(inst)
			if found != null:
				var xform := Transform3D.IDENTITY
				var n: Node = found
				while n != null and n != inst:
					if n is Node3D:
						xform = (n as Node3D).transform * xform
					n = n.get_parent()
				result = {"mesh": found.mesh, "transform": xform}
			inst.free()
	if result.is_empty():
		push_warning("WorldBuilder: could not extract a mesh from %s" % path)
	_mesh_cache[path] = result
	return result


func _find_mesh_instance(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh_instance(child)
		if found != null:
			return found
	return null


func _add_cylinder_colliders(node_name: String, entries: Array) -> void:
	if entries.is_empty():
		return
	var body := StaticBody3D.new()
	body.name = node_name
	add_child(body)
	for entry in entries:
		var col := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = float(entry[1])
		shape.height = float(entry[2])
		col.shape = shape
		col.position = (entry[0] as Vector3) + Vector3(0.0, float(entry[2]) * 0.5, 0.0)
		body.add_child(col)


func _add_cylinder_collider(pos: Vector3, radius: float, height: float) -> void:
	var col := CollisionShape3D.new()
	var shape := CylinderShape3D.new()
	shape.radius = radius
	shape.height = height
	col.shape = shape
	col.position = pos
	_village_body.add_child(col)


func _add_box_collider(pos: Vector3, size: Vector3, rot_deg: float) -> void:
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	col.position = pos
	col.rotation.y = deg_to_rad(rot_deg)
	_village_body.add_child(col)
