class_name TerrainStreamer
extends Node3D
## Keeps a fixed radius of terrain chunks loaded around the player.

const CHUNK_SIZE: float = 32.0
const LOAD_RADIUS: int = 2

var _chunks: Dictionary = {}
var _player: Node3D

func _process(_delta: float) -> void:
	if _player == null:
		return
	var px: int = int(floor(_player.global_position.x / CHUNK_SIZE))
	var pz: int = int(floor(_player.global_position.z / CHUNK_SIZE))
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

func _create_chunk(cx: int, cz: int) -> MeshInstance3D:
	var chunk := MeshInstance3D.new()
	chunk.position = Vector3(cx * CHUNK_SIZE, 0, cz * CHUNK_SIZE)
	add_child(chunk)
	return chunk
