class_name StarField
extends MeshInstance3D
## Builds the 400-star dome mesh at runtime, so the world scene file stays small.

const STAR_COUNT: int = 400


func _ready() -> void:
	mesh = _build_mesh()
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/starfield.gdshader")
	mat.set_shader_parameter("star_opacity", 0.0)
	material_override = mat
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_mesh() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in STAR_COUNT:
		var dir := Vector3(rng.randf_range(-1.0, 1.0), rng.randf_range(0.2, 1.0), rng.randf_range(-1.0, 1.0)).normalized()
		var center := dir * 300.0
		var right := Vector3.UP.cross(dir)
		if right.length() < 0.01:
			right = Vector3.RIGHT
		var up := right.cross(dir).normalized()
		var size: float = rng.randf_range(0.9, 1.8) * (1.9 if rng.randf() < 0.07 else 1.0)
		var bright: float = rng.randf_range(0.55, 1.0)
		var tint := Color(0.8 + 0.2 * rng.randf(), 0.86 + 0.1 * rng.randf(), 1.0, bright)
		for k in 4:
			st.set_color(tint)
			st.set_uv(Vector2.ZERO)
			var corners := [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]
			st.add_vertex(center + right * corners[k].x * size + up * corners[k].y * size)
	for i in STAR_COUNT:
		for idx in [0, 2, 1, 0, 3, 2]:
			st.add_index(i * 4 + idx)
	return st.commit()
