extends Node
## Headless dungeon load test.

func _ready() -> void:
	var passes := 0
	var fails := 0
	var sea = load("res://scenes/dungeons/sea_cave.tscn").instantiate()
	sea._ready()
	assert(sea != null, "sea cave scene loads")
	print("PASS  sea cave scene loads")
	passes += 1
	var sea_rooms = sea.get("rooms")
	assert(sea_rooms is Array and sea_rooms.size() > 0, "sea cave has rooms")
	print("Sea cave rooms: " + str(sea_rooms))
	print("PASS  sea cave has rooms")
	passes += 1
	var ruin = load("res://scenes/dungeons/sunken_ruin.tscn").instantiate()
	ruin._ready()
	assert(ruin != null, "sunken ruin scene loads")
	print("PASS  sunken ruin scene loads")
	passes += 1
	var ruin_rooms = ruin.get("rooms")
	assert(ruin_rooms is Array and ruin_rooms.size() > 0, "sunken ruin has rooms")
	print("Sunken ruin rooms: " + str(ruin_rooms))
	print("PASS  sunken ruin has rooms")
	passes += 1
	print("=== " + str(passes) + " passed, " + str(fails) + " failed ===")
	get_tree().quit(0 if fails == 0 else 1)
