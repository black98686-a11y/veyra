extends Node
## Crafting test: craft one item end to end.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	await _run()

func _run() -> void:
	var inv = get_node("/root/InventoryManager")
	var craft = get_node("/root/CraftingManager")
	inv.clear()
	inv.add_item("iron", 5)
	inv.add_item("coins", 10)
	_check(craft.can_craft("iron_lantern"), "can craft iron lantern")
	var res = craft.craft("iron_lantern")
	print("Craft result: " + str(res))
	_check(bool(res.get("ok", false)), "craft succeeds")
	_check(inv.get_count("lantern_mk2") == 1, "result in inventory")
	_check(inv.get_count("iron") == 2, "iron consumed")
	print("=== %d passed, %d failed ===" % [_passes, _failures])
	get_tree().quit(0 if _failures == 0 else 1)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
