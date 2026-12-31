extends Node
## Dialogue test: walks one branch and reports the chosen line.

var _failures: int = 0
var _passes: int = 0
var _last_speaker: String = ""
var _last_text: String = ""
var _last_choices: Array = []

func _ready() -> void:
	await _run()

func _run() -> void:
	DialogueManager.dialogue_line.connect(_on_line)
	DialogueManager.start_dialogue("elder_maren", "start")
	await get_tree().process_frame
	_check(_last_speaker == "Elder Maren", "first line speaker", _last_speaker)
	_check(_last_choices.size() >= 2, "has choices", str(_last_choices.size()))
	DialogueManager.choose(0)
	await get_tree().process_frame
	_check(_last_text.find("beacons") >= 0 or _last_text.find("Beacons") >= 0, "branch line reported", _last_text)
	print("Chosen line: " + _last_text)
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _on_line(speaker: String, text: String, choices: Array) -> void:
	_last_speaker = speaker
	_last_text = text
	_last_choices = choices

func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label + ("  (%s)" % detail if detail != "" else ""))
