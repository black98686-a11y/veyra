extends Node
## Renders release screenshots into docs/screenshots/ using the headless display driver.
## Run with:
##   godot --path . --display-driver headless --rendering-driver opengl3 --resolution 1280x720 res://tools/screenshots.tscn
## Produces at least six PNGs, each under 1 MB.

const OUT_DIR: String = "res://docs/screenshots"

const SHOTS: Array = [
	{"name": "01_title_screen", "scene": "res://scenes/menus/main_menu.tscn", "frames": 20},
	{"name": "02_pause_menu", "scene": "res://scenes/menus/pause_menu.tscn", "frames": 20},
	{"name": "03_settings", "scene": "res://scenes/menus/settings_screen.tscn", "frames": 20},
	{"name": "04_save_slots", "scene": "res://scenes/menus/save_slot_screen.tscn", "frames": 20},
	{"name": "05_world_village", "scene": "res://scenes/world/main_world.tscn", "frames": 40},
	{"name": "06_dungeon_sea_cave", "scene": "res://scenes/dungeons/sea_cave.tscn", "frames": 40},
	{"name": "07_boss_crown_spire", "scene": "res://scenes/world/crown_spire.tscn", "frames": 40},
	{"name": "08_credits", "scene": "res://scenes/menus/credits_screen.tscn", "frames": 20},
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var saved: int = 0
	for shot in SHOTS:
		var packed := load(shot["scene"]) as PackedScene
		if packed == null:
			printerr("[screenshots] could not load " + shot["scene"])
			continue
		var inst = packed.instantiate()
		add_child(inst)
		for i in shot["frames"]:
			await get_tree().process_frame
		await RenderingServer.frame_post_draw
		var image: Image = get_viewport().get_texture().get_image()
		var path: String = OUT_DIR + "/" + shot["name"] + ".png"
		var err: int = image.save_png(ProjectSettings.globalize_path(path))
		if err == OK:
			saved += 1
			print("[screenshots] saved " + path)
		else:
			printerr("[screenshots] failed " + path + " err " + str(err))
		inst.queue_free()
		await get_tree().process_frame
	print("[screenshots] saved %d screenshots" % saved)
	get_tree().quit(0)
