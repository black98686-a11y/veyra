extends Node
## Secrets test: collect all five, report epilogue bonus.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	var sm = get_node("/root/SecretManager")
	sm.collected.clear()
	for sid in sm.fragments.keys():
		_check(sm.collect(String(sid)), "collect " + String(sid))
		_check(sm.get_fragment(String(sid)) != "", "fragment " + String(sid))
	_check(sm.all_collected(), "all secrets collected")
	_check(sm.epilogue_bonus(), "epilogue bonus unlocked")
	print("Epilogue bonus: " + str(sm.epilogue_bonus()))
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
