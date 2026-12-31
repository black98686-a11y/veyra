extends Node
## Skills test: unlock and use one skill.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	var skills = get_node("/root/SkillManager")
	skills.skill_points = 0
	skills.unlocked.clear()
	skills.grant_points(1)
	_check(skills.can_unlock("dash_trail"), "can unlock dash trail")
	_check(skills.unlock("dash_trail"), "unlock dash trail")
	_check(skills.unlocked.has("dash_trail"), "dash trail unlocked")
	_check(skills.use("dash_trail"), "use dash trail")
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
