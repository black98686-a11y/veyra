extends Node
## Quest state test: runs one main quest to the end.

var _failures: int = 0
var _passes: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	QuestManager.reset()
	_check(not QuestManager.is_quest_active("main_1"), "main_1 inactive initially")
	var ok := QuestManager.start_quest("main_1")
	_check(ok, "start main_1")
	_check(QuestManager.is_quest_active("main_1"), "main_1 active")
	QuestManager.complete_objective("main_1", "kindle_b1")
	_check(QuestManager.get_quest_state("main_1") == "active", "still active after first obj", QuestManager.get_quest_state("main_1"))
	QuestManager.complete_objective("main_1", "talk_maren")
	_check(QuestManager.is_quest_completed("main_1"), "main_1 completed")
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
