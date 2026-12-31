extends Node
## Headless inventory test.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	var inv = get_node("/root/InventoryManager")
	inv.clear()
	_check(inv.add_item("iron", 3), "add iron")
	_check(inv.get_count("iron") == 3, "iron count 3")
	inv.add_item("iron", 2)
	_check(inv.get_count("iron") == 5, "iron stacks to 5")
	_check(inv.remove_item("iron", 2), "remove iron")
	_check(inv.get_count("iron") == 3, "iron count 3 after remove")
	_check(not inv.remove_item("iron", 10), "remove too many fails")
	inv.add_item("herb", 1)
	inv.sort_inventory()
	_check(inv.slots[0]["item"] != "", "sort fills first slot")
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
