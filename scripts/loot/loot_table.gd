extends RefCounted
## Rolls loot drops from a table defined in data/loot_tables.json.

class_name LootTable

static var tables: Dictionary = {}

static func load_tables() -> void:
	if not tables.is_empty():
		return
	var path := "res://data/loot_tables.json"
	if not FileAccess.file_exists(path):
		return
	var file := FileAccess.open(path, FileAccess.READ)
	var text := file.get_as_text()
	file.close()
	var json := JSON.new()
	if json.parse(text) != OK:
		return
	var data = json.data
	if data is Dictionary and data.has("tables"):
		tables = data["tables"]

static func roll(table_id: String) -> Array[String]:
	load_tables()
	var result: Array[String] = []
	if not tables.has(table_id):
		return result
	var table = tables[table_id]
	var rolls: int = table.get("rolls", 1)
	for r in rolls:
		var pool: Array = table.get("pool", [])
		var total: float = 0.0
		for entry in pool:
			total += entry.get("weight", 1.0)
		var pick: float = randf() * total
		var acc: float = 0.0
		for entry in pool:
			acc += entry.get("weight", 1.0)
			if pick <= acc:
				result.append(entry["item"])
				break
	for g in table.get("guaranteed", []):
		result.append(g)
	return result

static func possible_items(table_id: String) -> Array[String]:
	load_tables()
	var out: Array[String] = []
	if not tables.has(table_id):
		return out
	var table = tables[table_id]
	for entry in table.get("pool", []):
		if not out.has(entry["item"]):
			out.append(entry["item"])
	for g in table.get("guaranteed", []):
		if not out.has(g):
			out.append(g)
	return out

static func all_table_ids() -> Array:
	load_tables()
	return tables.keys()
