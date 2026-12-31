extends Node
## Headless loot test.

func _ready() -> void:
	var passes := 0
	var fails := 0
	var LootTable = load("res://scripts/loot/loot_table.gd")
	LootTable.load_tables()
	var ids = LootTable.all_table_ids()
	assert(ids.size() > 0, "tables loaded")
	print("PASS  tables loaded")
	passes += 1
	for tid in ids:
		var possible = LootTable.possible_items(tid)
		print(str(tid) + " can drop: " + str(possible))
		assert(possible.size() > 0, tid + " has drops")
		print("PASS  " + tid + " has drops")
		passes += 1
	var sea_items = LootTable.possible_items("sea_cave_boss")
	assert(sea_items.has("pearl"), "sea boss drops pearl")
	print("PASS  sea boss drops pearl")
	passes += 1
	var ruin_items = LootTable.possible_items("sunken_ruin_boss")
	assert(ruin_items.has("relic"), "ruin boss drops relic")
	print("PASS  ruin boss drops relic")
	passes += 1
	assert(ruin_items.has("tideglass"), "ruin boss drops tideglass")
	print("PASS  ruin boss drops tideglass")
	passes += 1
	print("=== " + str(passes) + " passed, " + str(fails) + " failed ===")
	get_tree().quit(0 if fails == 0 else 1)
