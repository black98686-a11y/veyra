extends Node
## Performance test: report chunk count and frame time for busy village and boss arena.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	# Busy village scene
	var streamer := TerrainStreamer.new()
	add_child(streamer)
	var player := Node3D.new()
	add_child(player)
	streamer.set_target(player)
	var enemies: Array = []
	for i in 20:
		var e: Node = (load("res://scripts/enemies/shore_crawler.gd") as Script).new()
		enemies.append(e)
		add_child(e)
	var peak_nodes: int = get_tree().get_node_count()
	var peak_chunks: int = 0
	var peak_frame_ms: float = 0.0
	for step in range(20):
		player.global_position = Vector3(step * 8.0, 0, 0)
		await get_tree().process_frame
		await get_tree().process_frame
		peak_chunks = maxi(peak_chunks, streamer.loaded_count)
		peak_nodes = maxi(peak_nodes, get_tree().get_node_count())
		peak_frame_ms = maxf(peak_frame_ms, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	print("PERF busy_village: peak_nodes=%d peak_chunks=%d frame_ms=%.3f budget_chunks=%d" % [peak_nodes, peak_chunks, peak_frame_ms, TerrainStreamer.MAX_LOADED])
	_check(peak_chunks <= TerrainStreamer.MAX_LOADED, "busy village chunks within budget")
	_check(peak_frame_ms <= 16.666, "busy village frame time within 60fps budget")

	# Boss arena scene
	for e in enemies:
		e.queue_free()
	await get_tree().process_frame
	var boss = (load("res://scripts/bosses/crown_warden_final.gd") as Script).new()
	add_child(boss)
	var boss_enemies: Array = []
	for i in 8:
		var e2: Node = (load("res://scripts/enemies/ridge_sentinel.gd") as Script).new()
		boss_enemies.append(e2)
		add_child(e2)
	var peak_nodes2: int = get_tree().get_node_count()
	var peak_frame_ms2: float = 0.0
	for i in 30:
		await get_tree().process_frame
		peak_nodes2 = maxi(peak_nodes2, get_tree().get_node_count())
		peak_frame_ms2 = maxf(peak_frame_ms2, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
	print("PERF boss_arena: peak_nodes=%d frame_ms=%.3f" % [peak_nodes2, peak_frame_ms2])
	_check(peak_frame_ms2 <= 16.666, "boss arena frame time within 60fps budget")

	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
