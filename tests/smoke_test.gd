extends Node
## Smoke test for Veyra. Runs headless and exits with 0 on success, non-zero on failure.

var _failures: int = 0
var _passes: int = 0

const SmokeWorld := preload("res://tests/smoke_world.gd")
const SmokeSystems := preload("res://tests/smoke_systems.gd")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# --- Autoloads ---
	_check(GameInput != null, "GameInput autoload present")
	_check(GameSettings != null, "GameSettings autoload present")
	_check(AudioDirector != null, "AudioDirector autoload present")
	_check(SceneFlow != null, "SceneFlow autoload present")

	# --- Input map ---
	_check(InputMap.has_action(&"move_forward"), "input action move_forward exists")
	_check(InputMap.has_action(&"move_back"), "input action move_back exists")
	_check(InputMap.has_action(&"move_left"), "input action move_left exists")
	_check(InputMap.has_action(&"move_right"), "input action move_right exists")
	_check(InputMap.has_action(&"jump"), "input action jump exists")
	_check(InputMap.has_action(&"sprint"), "input action sprint exists")
	_check(InputMap.has_action(&"interact"), "input action interact exists")
	_check(InputMap.has_action(&"dodge"), "input action dodge exists")
	_check(InputMap.has_action(&"pause"), "input action pause exists")

	await SmokeWorld.run(self)
	await SmokeSystems.run(self)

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


func _wait_physics(n: int) -> void:
	for i in range(n):
		await get_tree().physics_frame


func _wait_frames(n: int) -> void:
	for i in range(n):
		await get_tree().process_frame
