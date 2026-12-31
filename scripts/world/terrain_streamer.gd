class_name TerrainStreamer
extends Node3D
## Keeps a fixed grid of terrain chunks loaded around a target node.
## Each chunk is a MeshInstance3D with a heightmap mesh sampled from WorldLayout.

const CHUNK_SIZE: float = 32.0
const LOAD_RADIUS: int = 2
const CHUNKS_PER_SIDE: int = LOAD_RADIUS * 2 + 1
const MAX_LOADED: int = CHUNKS_PER_SIDE * CHUNKS_PER_SIDE

var _chunks: Dictionary = {}
var _target: Node3D
var loaded_count: int = 0

func set_target(t: Node3D) -> void:
	_target = t

func _process(_delta: float) -> void:
	if _target == null:
		return
	var px: int = int(floor(_target.global_position.x / CHUNK_SIZE))
	var pz: int = int(floor(_target.global_position.z / CHUNK_SIZE))
	# Load needed chunks
	for x in range(px - LOAD_RADIUS, px + LOAD_RADIUS + 1):
		for z in range(pz - LOAD_RADIUS, pz + LOAD_RADIUS + 1):
			var key := Vector2i(x, z)
			if not _chunks.has(key):
				_chunks[key] = _create_chunk(x, z)
	# Unload distant chunks
	for key in _chunks.keys():
		if abs(key.x - px) > LOAD_RADIUS or abs(key.y - pz) > LOAD_RADIUS:
			var chunk = _chunks[key]
			chunk.queue_free()
			_chunks.erase(key)
	loaded_count = _chunks.size()

func get_loaded_keys() -> Array:
	return _chunks.keys()

func _create_chunk(cx: int, cz: int) -> MeshInstance3D:
	var chunk := MeshInstance3D.new()
	chunk.name = "Chunk_%d_%d" % [cx, cz]
	# Generate heightmap mesh for this chunk
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var res: int = 9
	var step: float = CHUNK_SIZE / float(res - 1)
	for i in range(res):
		for j in range(res):
			var wx: float = (cx * CHUNK_SIZE) + i * step
			var wz: float = (cz * CHUNK_SIZE) + j * step
			var h: float = WorldLayout.height_at(wx, wz)
			st.add_vertex(Vector3(i * step, h, j * step))
	# Indices
	for i in range(res - 1):
		for j in range(res - 1):
			var a: int = i * res + j
			var b: int = (i + 1) * res + j
			var c: int = i * res + (j + 1)
			var d: int = (i + 1) * res + (j + 1)
			st.add_index(a)
			st.add_index(b)
			st.add_index(c)
			st.add_index(b)
			st.add_index(d)
			st.add_index(c)
	st.generate_normals()
	chunk.mesh = st.commit()
	add_child(chunk)
	return chunk
