extends Node3D
class_name WorldBuilder
## Builds the forest, rocks, undergrowth, village and trail camp.

const SEED: int = 42
const NATURE_DIR: String = "res://assets/thirdparty/kenney_nature_kit/models/gltf_format/"
const TOWN_DIR: String = "res://assets/thirdparty/kenney_fantasy_town_kit/models/glb_format/"

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var stats: Dictionary = {}
var _village_body: StaticBody3D


func build() -> void:
	if get_child_count() > 0:
		return
	_rng.seed = SEED
	stats = {}
	_build_forest()
	_build_rocks()
	_build_undergrowth()
	_build_village_at(WorldLayout.VILLAGE_CENTER, WorldLayout.VILLAGE_HEIGHT, 1.0, 0)
	_build_village_at(WorldLayout.VILLAGE2_CENTER, WorldLayout.VILLAGE2_HEIGHT, 0.7, 1)
	_build_coastal_extras(WorldLayout.VILLAGE2_CENTER, WorldLayout.VILLAGE2_HEIGHT)
	_build_village_at(WorldLayout.VILLAGE3_CENTER, WorldLayout.VILLAGE3_HEIGHT, 0.5, 2)
	_build_trail_camp()


func _build_forest() -> void:
	var trees: Array = []
	for i in 390:
		var x: float = _rng.randf_range(-110.0, 110.0)
		var z: float = _rng.randf_range(-110.0, 110.0)
		if not _tree_spot_ok(x, z):
			continue
		trees.append(Transform3D(Basis().scaled(Vector3.ONE * _rng.randf_range(0.9, 1.4)), Vector3(x, WorldLayout.height_at(x, z), z)))
	_add_multimesh("Trees", NATURE_DIR + "tree_oak.glb", trees, true)
	stats["trees"] = trees.size()


func _tree_spot_ok(x: float, z: float) -> bool:
	var p := Vector2(x, z)
	if p.length() > 112.0:
		return false
	if WorldLayout.height_at(x, z) < WorldLayout.WATER_LEVEL + 0.5:
		return false
	if p.distance_to(WorldLayout.VILLAGE_CENTER) < WorldLayout.VILLAGE_RADIUS + 3.0:
		return false
	if p.distance_to(WorldLayout.BEACON_POS) < 14.0:
		return false
	return true


func _build_rocks() -> void:
	var rocks: Array = []
	for i in 120:
		var x: float = _rng.randf_range(-100.0, 100.0)
		var z: float = _rng.randf_range(-100.0, 100.0)
		var p := Vector2(x, z)
		if p.length() > 110.0:
			continue
		if WorldLayout.height_at(x, z) < WorldLayout.WATER_LEVEL + 0.3:
			continue
		if p.distance_to(WorldLayout.VILLAGE_CENTER) < 8.0:
			continue
		rocks.append(Transform3D(Basis().scaled(Vector3.ONE * _rng.randf_range(0.6, 1.3)).rotated(Vector3.UP, _rng.randf_range(0, TAU)), Vector3(x, WorldLayout.height_at(x, z), z)))
	_add_multimesh("Rocks", NATURE_DIR + "rock_largeA.glb", rocks, true)
	stats["rocks"] = rocks.size()


func _build_undergrowth() -> void:
	var plants: Array = []
	var mushrooms: Array = []
	for i in 1000:
		var x: float = _rng.randf_range(-105.0, 105.0)
		var z: float = _rng.randf_range(-105.0, 105.0)
		var p := Vector2(x, z)
		if p.length() > 112.0:
			continue
		if WorldLayout.height_at(x, z) < WorldLayout.WATER_LEVEL + 0.2:
			continue
		if p.distance_to(WorldLayout.VILLAGE_CENTER) < 7.5:
			continue
		plants.append(Transform3D(Basis().scaled(Vector3.ONE * _rng.randf_range(0.7, 1.1)), Vector3(x, WorldLayout.height_at(x, z), z)))
	for i in 80:
		var x: float = _rng.randf_range(-100.0, 100.0)
		var z: float = _rng.randf_range(-100.0, 100.0)
		var p := Vector2(x, z)
		if p.length() > 110.0:
			continue
		if WorldLayout.height_at(x, z) < WorldLayout.WATER_LEVEL + 0.2:
			continue
		mushrooms.append(Transform3D(Basis().scaled(Vector3.ONE * _rng.randf_range(0.8, 1.2)), Vector3(x, WorldLayout.height_at(x, z), z)))
	_add_multimesh("Plants", NATURE_DIR + "plant_small.glb", plants, false)
	_add_multimesh("Mushrooms", NATURE_DIR + "mushroom_red.glb", mushrooms, false)
	stats["plants"] = plants.size()
	stats["mushrooms"] = mushrooms.size()


func _build_village_at(c: Vector2, y: float, size: float = 1.0, village_index: int = 0) -> void:
	_village_body = StaticBody3D.new()
	_village_body.name = "VillageColliders"
	add_child(_village_body)

	_place_prop("Fountain", TOWN_DIR + "fountain-round.glb", Vector3(c.x, y, c.y), 1.9 * size, 20.0)
	_add_cylinder_collider(Vector3(c.x, y + 0.35, c.y), 1.85 * size, 0.9)
	_add_well(Vector3(c.x + 3.0 * size, y, c.y + 2.0 * size), size)

	var wm_pos := Vector3(c.x + 11.2 * size, y, c.y - 9.4 * size)
	_place_prop("Windmill", TOWN_DIR + "windmill.glb", wm_pos + Vector3(0.0, 1.56 * 1.75 * size, 0.0), 1.75 * size, -25.0)
	_add_cylinder_collider(wm_pos + Vector3(0.0, 2.0 * size, 0.0), 1.0 * size, 4.0 * size)

	_place_prop("StallA", TOWN_DIR + "stall.glb", Vector3(c.x - 4.6 * size, y, c.y + 3.6 * size), 2.1 * size, 35.0)
	_place_prop("StallB", TOWN_DIR + "stall.glb", Vector3(c.x + 4.9 * size, y, c.y - 3.8 * size), 2.1 * size, -125.0)
	_place_prop("Cart", TOWN_DIR + "cart.glb", Vector3(c.x - 7.4 * size, y, c.y - 4.2 * size), 1.9 * size, 65.0)
	_add_box_collider(Vector3(c.x - 4.6 * size, y + 0.5 * size, c.y + 3.6 * size), Vector3(1.2 * size, 1.0 * size, 2.0 * size), 35.0)
	_add_box_collider(Vector3(c.x + 4.9 * size, y + 0.5 * size, c.y - 3.8 * size), Vector3(1.2 * size, 1.0 * size, 2.0 * size), -125.0)
	_add_box_collider(Vector3(c.x - 7.4 * size, y + 0.5 * size, c.y - 4.2 * size), Vector3(1.2 * size, 0.9 * size, 2.4 * size), 65.0)

	_build_cottages(c, y, size)

	var ring: int = int(8 * size)
	for i in ring:
		var angle: float = TAU * float(i) / float(ring) + 0.35
		var lp := Vector3(c.x + cos(angle) * 7.2 * size, y, c.y + sin(angle) * 7.2 * size)
		_add_lantern(lp, 1.15 * size)

	var town_trees: Array = [
		[Vector3(c.x - 11.0 * size, y, c.y + 7.5 * size), 1.9 * size],
		[Vector3(c.x + 2.0 * size, y, c.y + 10.6 * size), 1.7 * size],
		[Vector3(c.x + 10.8 * size, y, c.y + 4.2 * size), 1.8 * size],
		[Vector3(c.x - 2.2 * size, y, c.y - 11.4 * size), 1.6 * size],
	]
	for entry in town_trees:
		var tp: Vector3 = entry[0]
		_place_prop("TownTree", TOWN_DIR + "tree-high.glb", Vector3(tp.x, WorldLayout.height_at(tp.x, tp.z), tp.z), float(entry[1]), _rng.randf_range(0.0, 360.0))
		_add_cylinder_collider(Vector3(tp.x, y + 2.0 * size, tp.z), 0.4 * size, 3.0 * size)

	_build_village_npcs(c, y, size)

	var fence_angles: Array[float] = [-150.0, -130.0, -110.0, -70.0, -50.0, -30.0]
	for deg in fence_angles:
		var a: float = deg_to_rad(deg)
		var fp := Vector3(c.x + cos(a) * 12.2 * size, 0.0, c.y + sin(a) * 12.2 * size)
		fp.y = WorldLayout.height_at(fp.x, fp.z)
		var fence: Node3D = _place_prop("Fence", TOWN_DIR + "fence.glb", fp, 2.4 * size, rad_to_deg(-a) + 90.0)
		var mirror: Node3D = _place_prop("Fence", TOWN_DIR + "fence.glb", fp, 2.4 * size, rad_to_deg(-a) + 270.0)
		fence.position.x += cos(a + PI * 0.5) * 0.6 * size
		mirror.position.x -= cos(a + PI * 0.5) * 0.6 * size


func _build_cottages(c: Vector2, y: float, size: float = 1.0) -> void:
	var houses: Array = [
		{"pos": Vector3(c.x - 6.0 * size, y, c.y + 6.0 * size), "w": 3, "d": 3, "rot": 20.0, "style": "stone"},
		{"pos": Vector3(c.x + 5.0 * size, y, c.y + 7.0 * size), "w": 4, "d": 3, "rot": -15.0, "style": "wood"},
		{"pos": Vector3(c.x - 3.0 * size, y, c.y - 7.0 * size), "w": 3, "d": 4, "rot": 110.0, "style": "stone"},
		{"pos": Vector3(c.x + 7.0 * size, y, c.y - 5.0 * size), "w": 4, "d": 4, "rot": -80.0, "style": "wood"},
	]
	for spec in houses:
		var root := Node3D.new()
		root.name = "Cottage"
		root.position = spec["pos"]
		root.rotation_degrees.y = spec["rot"]
		add_child(root)
		_cottage_pieces(root, int(spec["w"]), int(spec["d"]), String(spec["style"]), size)
		_add_box_collider(spec["pos"] + Vector3(0, 1.0 * size, 0), Vector3(2.0 * size, 2.0 * size, 2.0 * size), spec["rot"])


func _cottage_pieces(root: Node3D, w: int, d: int, style: String, size: float = 1.0) -> void:
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(0.6, 0.5, 0.4) if style == "stone" else Color(0.5, 0.35, 0.2)
	var roof_mat := StandardMaterial3D.new()
	roof_mat.albedo_color = Color(0.4, 0.2, 0.15)
	var walls := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(w * size, 2.0 * size, d * size)
	walls.mesh = box
	walls.material_override = wall_mat
	walls.position = Vector3(0, 1.0 * size, 0)
	root.add_child(walls)
	var roof := MeshInstance3D.new()
	var roof_box := BoxMesh.new()
	roof_box.size = Vector3(w * size + 0.2 * size, 0.3 * size, d * size + 0.2 * size)
	roof.mesh = roof_box
	roof.material_override = roof_mat
	roof.position = Vector3(0, 2.15 * size, 0)
	root.add_child(roof)


func _build_coastal_extras(c: Vector2, y: float) -> void:
	_place_prop("Bridge", "res://assets/thirdparty/kenney_nature_kit/models/gltf_format/bridge_wood.glb", Vector3(c.x + 5.0, y, c.y - 3.0), 2.0, 0.0)
	var dock := StaticBody3D.new()
	dock.name = "Dock"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(6.0, 0.3, 2.0)
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = Vector3(c.x + 8.0, y + 0.15, c.y + 2.0)
	dock.add_child(mi)
	add_child(dock)
	var boat := StaticBody3D.new()
	boat.name = "Boat"
	var hull := BoxMesh.new()
	hull.size = Vector3(3.0, 0.6, 1.2)
	var hull_mi := MeshInstance3D.new()
	hull_mi.mesh = hull
	hull_mi.position = Vector3(c.x + 8.0, y + 0.3, c.y + 2.0)
	boat.add_child(hull_mi)
	var sail := BoxMesh.new()
	sail.size = Vector3(0.1, 2.0, 1.0)
	var sail_mi := MeshInstance3D.new()
	sail_mi.mesh = sail
	sail_mi.position = Vector3(c.x + 8.0, y + 1.3, c.y + 2.0)
	boat.add_child(sail_mi)
	add_child(boat)


func _build_trail_camp() -> void:
	var s := WorldLayout.SPAWN_POS
	var sy: float = WorldLayout.SPAWN_HEIGHT
	_place_prop("Campfire", NATURE_DIR + "campfire_stones.glb", Vector3(s.x - 2.8, sy, s.y + 4.2), 1.5, 0.0)
	_place_prop("CampfireLogs", NATURE_DIR + "campfire_logs.glb", Vector3(s.x - 2.8, sy + 0.12, s.y + 4.2), 1.4, 25.0)
	_place_prop("TentA", NATURE_DIR + "tent_smallClosed.glb", Vector3(s.x - 5.8, sy, s.y + 8.0), 2.1, 70.0)
	_place_prop("TentB", NATURE_DIR + "tent_detailedClosed.glb", Vector3(s.x + 3.8, sy, s.y + 8.6), 2.0, -40.0)
	_place_prop("LogSeat", NATURE_DIR + "log.glb", Vector3(s.x - 0.6, sy, s.y + 5.6), 2.0, 30.0)
	_place_prop("Sign", NATURE_DIR + "sign.glb", Vector3(s.x + 1.8, sy, s.y - 2.6), 1.5, 200.0)


func _add_lantern(pos: Vector3, s: float) -> void:
	var post: Node3D = _place_prop("Lantern", TOWN_DIR + "lantern.glb", pos, s, _rng.randf_range(0.0, 360.0))


func _add_well(pos: Vector3, size: float = 1.0) -> void:
	var well := StaticBody3D.new()
	well.name = "Well"
	well.position = pos
	var rim := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.9 * size
	cyl.bottom_radius = 1.0 * size
	cyl.height = 0.6 * size
	cyl.radial_segments = 12
	rim.mesh = cyl
	var rim_mat := StandardMaterial3D.new()
	rim_mat.albedo_color = Color(0.55, 0.5, 0.45)
	rim.material_override = rim_mat
	rim.position = Vector3(0, 0.3 * size, 0)
	well.add_child(rim)
	var water := MeshInstance3D.new()
	var wdisc := CylinderMesh.new()
	wdisc.top_radius = 0.75 * size
	wdisc.bottom_radius = 0.75 * size
	wdisc.height = 0.05 * size
	wdisc.radial_segments = 12
	water.mesh = wdisc
	var wmat := StandardMaterial3D.new()
	wmat.albedo_color = Color(0.2, 0.4, 0.6, 0.8)
	wmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	water.material_override = wmat
	water.position = Vector3(0, 0.05 * size, 0)
	well.add_child(water)
	var post := MeshInstance3D.new()
	var pcyl := CylinderMesh.new()
	pcyl.top_radius = 0.06 * size
	pcyl.bottom_radius = 0.06 * size
	pcyl.height = 1.6 * size
	pcyl.radial_segments = 8
	post.mesh = pcyl
	post.material_override = rim_mat
	post.position = Vector3(0.9 * size, 0.8 * size, 0)
	well.add_child(post)
	add_child(well)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var cshape := CylinderShape3D.new()
	cshape.radius = 1.0 * size
	cshape.height = 0.6 * size
	shape.shape = cshape
	body.position = pos + Vector3(0, 0.3 * size, 0)
	body.add_child(shape)
	_village_body.add_child(body)


func _build_village_npcs(c: Vector2, y: float, size: float) -> void:
	if not has_meta("village_idx"):
		set_meta("village_idx", 0)
	var vi: int = int(get_meta("village_idx"))
	set_meta("village_idx", vi + 1)
	var npc_sets: Array = [
		[{"id":"elder_maren","name":"Elder Maren","role":"Village Elder","dlg":"start"},
		 {"id":"blacksmith_ira","name":"Blacksmith Ira","role":"Blacksmith","dlg":"start"},
		 {"id":"herbalist_lia","name":"Herbalist Lia","role":"Herbalist","dlg":"start"},
		 {"id":"farmer_ed","name":"Farmer Ed","role":"Farmer","dlg":"start"}],
		[{"id":"fisher_tom","name":"Fisher Tom","role":"Fisher","dlg":"start"},
		 {"id":"merchant_sera","name":"Merchant Sera","role":"Merchant","dlg":"start"},
		 {"id":"sailor_pete","name":"Sailor Pete","role":"Sailor","dlg":"start"},
		 {"id":"child_mira","name":"Mira","role":"Child","dlg":"start"}],
		[{"id":"guard_captain","name":"Captain Rook","role":"Guard Captain","dlg":"start"},
		 {"id":"weaver_nia","name":"Weaver Nia","role":"Weaver","dlg":"start"},
		 {"id":"priest_aldric","name":"Priest Aldric","role":"Priest","dlg":"start"},
		 {"id":"elder_crown","name":"Elder Crown","role":"Crown Elder","dlg":"start"}],
	]
	var set: Array = npc_sets[vi % npc_sets.size()]
	for i in set.size():
		var info = set[i]
		var angle: float = TAU * float(i) / float(set.size())
		var pos := Vector3(c.x + cos(angle) * 4.0 * size, y, c.y + sin(angle) * 4.0 * size)
		var npc := CharacterBody3D.new()
		npc.name = info["name"].replace(" ", "")
		npc.set_script(load("res://scripts/npcs/npc.gd"))
		npc.set("npc_id", info["id"])
		npc.set("npc_name", info["name"])
		npc.set("role", info["role"])
		npc.set("dialogue_start", info["dlg"])
		var route: Array[Vector3] = []
		for j in 4:
			var a2: float = TAU * float(j) / 4.0
			route.append(Vector3(c.x + cos(a2) * 3.0 * size, y, c.y + sin(a2) * 3.0 * size))
		npc.set("route", route)
		npc.position = pos
		add_child(npc)

func _place_prop(node_name: String, path: String, pos: Vector3, scale_factor: float, rot_deg: float) -> Node3D:
	var scene := load(path) as PackedScene
	if scene == null:
		return null
	var inst := scene.instantiate() as Node3D
	if inst == null:
		return null
	inst.name = node_name
	inst.position = pos
	inst.scale = Vector3.ONE * scale_factor
	inst.rotation_degrees.y = rot_deg
	add_child(inst)
	return inst


func _add_multimesh(node_name: String, path: String, transforms: Array, cast_shadow: bool) -> void:
	var scene := load(path) as PackedScene
	if scene == null:
		return
	var mi := scene.instantiate() as MeshInstance3D
	if mi == null:
		var found := _find_mesh_instance(scene.instantiate())
		if found == null:
			return
		mi = found
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = mi.mesh
	multimesh.instance_count = transforms.size()
	for i in transforms.size():
		multimesh.set_instance_transform(i, transforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = multimesh
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)


func _mesh_info(path: String) -> Dictionary:
	return {}


func _find_mesh_instance(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var found := _find_mesh_instance(child)
		if found != null:
			return found
	return null


func _add_cylinder_colliders(node_name: String, entries: Array) -> void:
	pass


func _add_cylinder_collider(pos: Vector3, radius: float, height: float) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var shape := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = radius
	cyl.height = height
	shape.shape = cyl
	body.add_child(shape)
	_village_body.add_child(body)


func _add_box_collider(pos: Vector3, size: Vector3, rot_deg: float) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation_degrees.y = rot_deg
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	_village_body.add_child(body)
