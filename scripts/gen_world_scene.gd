extends SceneTree
## Regenerates scenes/world/main_world.tscn on its own.
## Run with: godot --headless --path . --script scripts/gen_world_scene.gd
## (Requires res://scenes/player/player.tscn to exist; run tools/build_scenes.gd for a full rebuild.)

func _initialize() -> void:
	var builder_script := load("res://tools/build_scenes.gd")
	if builder_script == null:
		printerr("[gen_world_scene] cannot load tools/build_scenes.gd")
		quit(1)
		return
	var builder = builder_script.new()
	var failures: Array[String] = builder._build_world()
	if failures.is_empty():
		print("[gen_world_scene] OK: wrote res://scenes/world/main_world.tscn")
		quit(0)
	else:
		for f in failures:
			printerr("[gen_world_scene] FAILED: " + f)
		quit(1)
