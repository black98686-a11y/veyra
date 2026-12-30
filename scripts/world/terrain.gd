class_name VeyraTerrain
extends StaticBody3D
## Builds the island mesh and its collision at load time from WorldLayout.height_at().

const NATURE_TEX: String = "res://assets/thirdparty/polyhaven/"
const TERRAIN_SHADER: String = "res://assets/shaders/terrain.gdshader"
const ROCK_BIAS: float = 0.02

var _mesh_instance: MeshInstance3D
var build_milliseconds: int = 0


func _ready() -> void:
	build()


func build() -> void:
	var start: int = Time.get_ticks_msec()
	var n: int = WorldLayout.GRID
	var cell: float = WorldLayout.CELL
	var half: float = WorldLayout.HALF

	# 1) Sample heights once so slope estimation is cheap.
	var heights := PackedFloat32Array()
	heights.resize(n * n)
	for iz in n:
		var z: float = -half + iz * cell
		for ix in n:
			var x: float = -half + ix * cell
			heights[iz * n + ix] = WorldLayout.height_at(x, z)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(_make_material())

	for iz in n:
		var z: float = -half + iz * cell
		for ix in n:
			var x: float = -half + ix * cell
			var h: float = heights[iz * n + ix]
			var h_l: float = heights[iz * n + maxi(ix - 1, 0)]
			var h_r: float = heights[iz * n + mini(ix + 1, n - 1)]
			var h_u: float = heights[maxi(iz - 1, 0) * n + ix]
			var h_d: float = heights[mini(iz + 1, n - 1) * n + ix]
			var normal := Vector3(h_l - h_r, 2.0 * cell, h_u - h_d).normalized()
			var slope: float = 1.0 - normal.y

			# Vertex colour channels are blend weights: r = dirt, g = sand, b = rock.
			var rock: float = smoothstep(0.16, 0.4, slope) * 0.92
			rock = maxf(rock, smoothstep(18.0, 24.0, h) * 0.55)
			rock += ROCK_BIAS if slope > 0.1 else 0.0
			rock = clampf(rock, 0.0, 1.0)

			var sand: float = (1.0 - smoothstep(1.1, 2.9, h)) * (1.0 - rock)
			var dirt: float = WorldLayout.dirt_weight(x, z) * (1.0 - rock) * (1.0 - sand * 0.6)

			st.set_normal(normal)
			st.set_uv(Vector2(x, z) / WorldLayout.WORLD_SIZE)
			st.set_color(Color(dirt, sand, rock, 1.0))
			st.add_vertex(Vector3(x, h, z))

	# 2) Indices (two triangles per cell).
	for iz in n - 1:
		for ix in n - 1:
			var a: int = iz * n + ix
			var b: int = a + 1
			var c: int = a + n
			var d: int = c + 1
			st.add_index(a)
			st.add_index(b)
			st.add_index(c)
			st.add_index(b)
			st.add_index(d)
			st.add_index(c)

	st.generate_tangents()
	var mesh: ArrayMesh = st.commit()

	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.name = "TerrainMesh"
	_mesh_instance.mesh = mesh
	add_child(_mesh_instance)

	var shape: Shape3D = mesh.create_trimesh_shape()
	var collision := CollisionShape3D.new()
	collision.name = "TerrainCollision"
	collision.shape = shape
	add_child(collision)

	build_milliseconds = Time.get_ticks_msec() - start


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
		push_warning("VeyraTerrain: missing texture %s (run scripts/fetch_assets.sh)" % path)
		return null
	return load(path) as Texture2D
