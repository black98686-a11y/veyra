extends Node
## Boss phase test: report all four phases of final fight.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	var boss = (load("res://scripts/bosses/crown_warden_final.gd") as Script).new()
	_check(boss != null, "final boss instantiates")
	for p in [1,2,3,4]:
		boss.run_phase(p)
		_check(boss.phase == p, "phase %d active" % p)
		print("Phase %d: %s" % [p, boss.phase_name])
	_check(boss.lantern_drain >= 0.0, "lantern drain present")
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
