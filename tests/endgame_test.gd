extends Node
## Endgame test: all beacons kindled, walk three rings, reach final trigger.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	var spire = load("res://scenes/world/crown_spire.tscn").instantiate()
	spire._ready()
	_check(spire != null, "spire loads")
	for i in 3:
		_check(spire.walk_ring(i), "walk ring %d" % (i + 1))
	_check(spire.final_trigger_reached, "final trigger reached")
	_check(spire.all_rings_visited(), "all rings visited")
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
