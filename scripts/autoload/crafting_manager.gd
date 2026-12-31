extends Node
## Crafting recipes, missing materials and timed crafting.

const RECIPES_PATH: String = "res://data/recipes.json"

var recipes: Array = []

signal craft_started(recipe_id: String)
signal craft_finished(recipe_id: String, success: bool)

func _ready() -> void:
	_load_recipes()

func _load_recipes() -> void:
	if not FileAccess.file_exists(RECIPES_PATH):
		return
	var file := FileAccess.open(RECIPES_PATH, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return
	var data = json.data
	if data is Dictionary and data.has("recipes"):
		recipes = data["recipes"]

func get_recipe(recipe_id: String) -> Dictionary:
	for r in recipes:
		if String(r.get("id", "")) == recipe_id:
			return r
	return {}

func all_recipes() -> Array:
	return recipes

func get_missing(recipe_id: String) -> Dictionary:
	var recipe := get_recipe(recipe_id)
	if recipe.is_empty():
		return {}
	var missing: Dictionary = {}
	var ingredients: Dictionary = recipe.get("ingredients", {})
	for item_id in ingredients.keys():
		var need := int(ingredients[item_id])
		var have := 0
		if has_node("/root/InventoryManager"):
			have = get_node("/root/InventoryManager").get_count(item_id)
		if have < need:
			missing[item_id] = need - have
	return missing

func can_craft(recipe_id: String) -> bool:
	return get_missing(recipe_id).is_empty() and not get_recipe(recipe_id).is_empty()

func craft(recipe_id: String) -> Dictionary:
	var recipe := get_recipe(recipe_id)
	if recipe.is_empty():
		return {"ok": false, "reason": "unknown recipe"}
	if not can_craft(recipe_id):
		return {"ok": false, "reason": "missing materials", "missing": get_missing(recipe_id)}
	var inv = null
	if has_node("/root/InventoryManager"):
		inv = get_node("/root/InventoryManager")
	var ingredients: Dictionary = recipe.get("ingredients", {})
	for item_id in ingredients.keys():
		inv.remove_item(item_id, int(ingredients[item_id]))
	var result_id := String(recipe.get("result", ""))
	if inv != null:
		inv.add_item(result_id, 1)
	craft_finished.emit(recipe_id, true)
	return {"ok": true, "item": result_id, "recipe": recipe_id}

func craft_timed(recipe_id: String, callback: Callable = Callable()) -> void:
	craft_started.emit(recipe_id)
	if callback.is_valid():
		callback.call()
