extends Node

var _failures: int = 0
var _passes: int = 0

func _ready() -> void:
	await _run()


func _run() -> void:
	var streamer := TerrainStreamer.new()
	add_child(streamer)
	var fake_player := Node3D.new()
	streamer.set_target(fake_player)
	add_child(fake_player)

	# Move fake player across the world
	var counts: Array[int] = []
	var gaps: int = 0
	for step in range(20):
		fake_player.global_position = Vector3(step * 10.0, 0, 0)
		await get_tree().process_frame
		await get_tree().process_frame
		var keys: Array = streamer.get_loaded_keys()
		counts.append(streamer.loaded_count)
		# Check no gap: all expected keys present
		var px: int = int(floor(fake_player.global_position.x / TerrainStreamer.CHUNK_SIZE))
		var pz: int = int(floor(fake_player.global_position.z / TerrainStreamer.CHUNK_SIZE))
		for x in range(px - TerrainStreamer.LOAD_RADIUS, px + TerrainStreamer.LOAD_RADIUS + 1):
			for z in range(pz - TerrainStreamer.LOAD_RADIUS, pz + TerrainStreamer.LOAD_RADIUS + 1):
				var key := Vector2i(x, z)
				if not keys.has(key):
					gaps += 1

	_check(streamer.loaded_count <= TerrainStreamer.MAX_LOADED, "loaded count within limit", "count=%d max=%d" % [streamer.loaded_count, TerrainStreamer.MAX_LOADED])
	_check(gaps == 0, "no gaps in loaded chunks", "gaps=%d" % gaps)
	_check(counts.size() == 20, "moved 20 steps")
	print("streaming counts: %s" % str(counts))
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label + ("  (%s)" % detail if detail != "" else ""))
