extends Node3D
## Workbench: timed crafting in villages.

var recipe_id: String = ""
var craft_time: float = 2.0
var _timer: float = 0.0
var _crafting: bool = false

signal craft_completed(recipe_id: String, success: bool)

func start_craft(rid: String) -> void:
	recipe_id = rid
	var r = CraftingManager.get_recipe(rid)
	craft_time = float(r.get("time", 2.0))
	_timer = craft_time
	_crafting = true

func _process(delta: float) -> void:
	if not _crafting:
		return
	_timer -= delta
	if _timer <= 0.0:
		_crafting = false
		var res = CraftingManager.craft(recipe_id)
		craft_completed.emit(recipe_id, bool(res.get("ok", false)))
