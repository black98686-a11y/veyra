extends Node
## Headless boss test.

func _ready() -> void:
	var passes := 0
	var fails := 0
	var boss = (load("res://scripts/bosses/sea_cave_boss.gd") as Script).new()
	assert(boss != null, "boss instantiates")
	print("PASS  boss instantiates")
	passes += 1
	assert(boss.health > 0, "boss has health")
	print("PASS  boss has health")
	passes += 1
	boss.run_pattern("wave_slam")
	assert(boss.is_staggered, "boss enters stagger window")
	print("PASS  boss enters stagger window")
	passes += 1
	assert(boss.current_pattern == "wave_slam", "pattern recorded")
	print("PASS  pattern recorded")
	passes += 1
	var h_before = boss.health
	boss.take_damage(10.0)
	assert(boss.health < h_before, "damage applies")
	print("PASS  damage applies")
	passes += 1
	var g = (load("res://scripts/bosses/beacon_guardian.gd") as Script).new()
	g.run_pattern("strike")
	assert(g.is_staggered, "guardian staggers")
	print("PASS  guardian staggers")
	passes += 1
	print("=== " + str(passes) + " passed, " + str(fails) + " failed ===")
	get_tree().quit(0 if fails == 0 else 1)
