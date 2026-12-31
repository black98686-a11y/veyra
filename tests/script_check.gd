extends Node
## Compiles every GDScript in the project inside a real SceneTree (autoloads available).
## Run with: godot --headless --path . res://tests/script_check.tscn
## Exits 0 when every script loads and compiles, 1 otherwise.

const ROOTS: Array[String] = ["res://scripts", "res://tools", "res://tests"]

var _failures: Array[String] = []
var _count: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _run() -> void:
	for root in ROOTS:
		_scan(root)
	print("=== script check: %d scripts, %d failed ===" % [_count, _failures.size()])
	for f in _failures:
		print("  FAILED: ", f)
	await get_tree().process_frame
	get_tree().quit(0 if _failures.is_empty() else 1)


func _scan(dir_path: String) -> void:
	var dir := DirAccess.open(dir_path)
	if dir == null:
		_failures.append("cannot open %s" % dir_path)
		return
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		var full: String = dir_path + "/" + entry
		if dir.current_is_dir():
			if not entry.begins_with("."):
				_scan(full)
		elif entry.ends_with(".gd"):
			_check_script(full)
		entry = dir.get_next()
	dir.list_dir_end()


func _check_script(path: String) -> void:
	_count += 1
	var script := load(path) as Script
	if script == null:
		_failures.append("%s (failed to load or compile)" % path)
		return
	if not script.can_instantiate():
		_failures.append("%s (cannot be instantiated; compile error?)" % path)
