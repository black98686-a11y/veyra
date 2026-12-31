extends Node
## Saves a screenshot of the main menu (needs a display; see tools/screenshot_tour.gd).
##   godot --path . --rendering-driver opengl3 --resolution 1280x720 res://tools/menu_shot.tscn

const MENU_SCENE: String = "res://scenes/menus/main_menu.tscn"
const OUT_PATH: String = "res://docs/screenshots/00_main_menu.png"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_run.call_deferred()


func _run() -> void:
	var menu := (load(MENU_SCENE) as PackedScene).instantiate()
	add_child(menu)
	for i in 14:
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var image: Image = get_viewport().get_texture().get_image()
	var error: int = image.save_png(ProjectSettings.globalize_path(OUT_PATH))
	if error == OK:
		print("[menu_shot] saved ", OUT_PATH)
	else:
		printerr("[menu_shot] could not save %s (error %d)" % [OUT_PATH, error])
	get_tree().quit(0 if error == OK else 1)
