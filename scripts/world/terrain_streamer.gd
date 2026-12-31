class_name TerrainStreamer
extends Node3D
## Keeps a fixed grid of terrain chunks loaded around a target node.
## Each chunk is a StaticBody3D with a heightmap mesh sampled from WorldLayout.

const CHUNK_SIZE: float = 32.0
const LOAD_RADIUS: int = 2
const CHUNKS_PER_SIDE: int = LOAD_RADIUS * 2 + 1
const MAX_LOADED: int = CHUNKS_PER_SIDE * CHUNKS_PER_SIDE
const RES: int = 9

const NATURE_TEX: String = "res://assets/thirdparty/polyhaven/"
const TERRAIN_SHADER: String = "res://assets/shaders/terrain.gdshader"

var _chunks: Dictionary = {}
var _target: Node3D
var loaded_count: int = 0

func set_target(t: Node3D) -> void:
	_target = t
	if _target != null and _target.is_inside_tree():
		_update_chunks()

func _process(_delta: float) -> void:
	if _target == null or not _target.is_inside_tree():
		return
	_update_chunks()

func _update_chunks() -> void:
	if _target == null or not _target.is_inside_tree():
		return
	var px: int = int(floor(_target.global_position.x / CHUNK_SIZE))
	var pz: int = int(floor(_target.global_position.z / CHUNK_SIZE))
	for x in range(px - LOAD_RADIUS, px + LOAD_RADIUS + 1):
		for z in range(pz - LOAD_RADIUS, pz + LOAD_RADIUS + 1):
			var key := Vector2i(x, z)
			if not _chunks.has(key):
				_chunks[key] = _create_chunk(x, z)
	for key in _chunks.keys():
		if abs(key.x - px) > LOAD_RADIUS or abs(key.y - pz) > LOAD_RADIUS:
			var chunk = _chunks[key]
			chunk.queue_free()
			_chunks.erase(key)
	loaded_count = _chunks.size()

func get_loaded_keys() -> Array:
	return _chunks.keys()

func _create_chunk(cx: int, cz: int) -> StaticBody3D:
	var chunk := StaticBody3D.new()
	chunk.name = "Chunk_%d_%d" % [cx, cz]
	chunk.position = Vector3(cx * CHUNK_SIZE, 0.0, cz * CHUNK_SIZE)

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Mesh"
	var mesh := _build_mesh(cx, cz)
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _make_material()
	chunk.add_child(mesh_instance)

	var shape := mesh.create_trimesh_shape()
	if shape != null:
		var collision := CollisionShape3D.new()
		collision.name = "Collision"
		collision.shape = shape
		chunk.add_child(collision)

	add_child(chunk)
	return chunk

func _build_mesh(cx: int, cz: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var step: float = CHUNK_SIZE / float(RES - 1)
	var heights := PackedFloat32Array()
	heights.resize(RES * RES)
	for j in range(RES):
		for i in range(RES):
			var wx: float = (cx * CHUNK_SIZE) + i * step
			var wz: float = (cz * CHUNK_SIZE) + j * step
			heights[j * RES + i] = WorldLayout.height_at(wx, wz)

	for j in range(RES):
		for i in range(RES):
			var wx: float = (cx * CHUNK_SIZE) + i * step
			var wz: float = (cz * CHUNK_SIZE) + j * step
			var h: float = heights[j * RES + i]
			var h_l: float = heights[j * RES + maxi(i - 1, 0)]
			var h_r: float = heights[j * RES + mini(i + 1, RES - 1)]
			var h_u: float = heights[maxi(j - 1, 0) * RES + i]
			var h_d: float = heights[mini(j + 1, RES - 1) * RES + i]
			var normal := Vector3(h_l - h_r, 2.0 * step, h_u - h_d).normalized()
			var slope: float = 1.0 - normal.y

			var rock: float = smoothstep(0.16, 0.4, slope) * 0.92
			rock = maxf(rock, smoothstep(18.0, 24.0, h) * 0.55)
			rock = clampf(rock, 0.0, 1.0)
			var sand: float = (1.0 - smoothstep(1.1, 2.9, h)) * (1.0 - rock)
			var dirt: float = WorldLayout.dirt_weight(wx, wz) * (1.0 - rock) * (1.0 - sand * 0.6)

			st.set_normal(normal)
			st.set_uv(Vector2(wx, wz) / WorldLayout.WORLD_SIZE)
			st.set_color(Color(dirt, sand, rock, 1.0))
			st.add_vertex(Vector3(i * step, h, j * step))

	for j in range(RES - 1):
		for i in range(RES - 1):
			var a: int = j * RES + i
			var b: int = j * RES + (i + 1)
			var c: int = (j + 1) * RES + i
			var d: int = (j + 1) * RES + (i + 1)
			st.add_index(a)
			st.add_index(b)
			st.add_index(c)
			st.add_index(b)
			st.add_index(d)
			st.add_index(c)

	st.generate_tangents()
	return st.commit()

func _make_material() -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load(TERRAIN_SHADER) as Shader
	material.set_shader_parameter("grass_albedo", _tex("leafy_grass/leafy_grass_diff_2k.jpg"))
	material.set_shader_parameter("grass_normal", _tex("leafy_grass/leafy_grass_nor_gl_2k.jpg"))
	material.set_shader_parameter("grass_rough", _tex("leafy_grass/leafy_grass_rough_2k.jpg"))
	material.set_shader_parameter("dirt_albedo", _tex("forest_ground_04/forest_ground_04_diff_2k.jpg"))
	material.set_shader_parameter("dirt_normal", _tex("forest_ground_04/forest_ground_04_nor_gl_2k.jpg"))
	material.set_shader_parameter("dirt_rough", _tex("forest_ground_04/forest_ground_04_rough_2k.jpg"))
	material.set_shader_parameter("sand_albedo", _tex("coast_sand_01/coast_sand_01_diff_2k.jpg"))
	material.set_shader_parameter("sand_normal", _tex("coast_sand_01/coast_sand_01_nor_gl_2k.jpg"))
	material.set_shader_parameter("sand_rough", _tex("coast_sand_01/coast_sand_01_rough_2k.jpg"))
	material.set_shader_parameter("rock_albedo", _tex("cliff_side/cliff_side_diff_2k.jpg"))
	material.set_shader_parameter("rock_normal", _tex("cliff_side/cliff_side_nor_gl_2k.jpg"))
	material.set_shader_parameter("rock_rough", _tex("cliff_side/cliff_side_rough_2k.jpg"))
	return material

func _tex(rel_path: String) -> Texture2D:
	var path: String = NATURE_TEX + rel_path
	if not ResourceLoader.exists(path):
		return null
	return load(path) as Texture2D
