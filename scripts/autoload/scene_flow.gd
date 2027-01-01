extends Node
## Scene switching with a fade-to-black overlay, plus small helpers shared by menus and world.

const MENU_SCENE: String = "res://scenes/menus/main_menu.tscn"
const WORLD_SCENE: String = "res://scenes/world/main_world.tscn"

## Marker files that prove scripts/fetch_assets.sh has been run.
const ASSET_MARKERS: Array[String] = [
	"res://assets/thirdparty/kenney_nature_kit/models/gltf_format/tree_oak_fall.glb",
	"res://assets/thirdparty/kenney_castle_kit/models/glb_format/tower-square-base.glb",
	"res://assets/thirdparty/kenney_fantasy_town_kit/models/glb_format/lantern.glb",
	"res://assets/thirdparty/kaykit_adventurers/Characters/gltf/Rogue_Hooded.glb",
	"res://assets/thirdparty/polyhaven/leafy_grass/leafy_grass_diff_2k.jpg",
]

const FADE_TIME: float = 0.35

var dungeon_return_point: Vector3 = Vector3.ZERO
var dungeon_return_pending: bool = false
var dungeon_return_scene: String = "res://scenes/world/main_world.tscn"

var _busy: bool = false
var _overlay_layer: CanvasLayer
var _overlay: ColorRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = 128
	add_child(_overlay_layer)
	_overlay = ColorRect.new()
	_overlay.color = Color(0.01, 0.015, 0.025, 1.0)
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.modulate.a = 0.0
	_overlay.visible = false
	_overlay_layer.add_child(_overlay)


## True when every third-party asset marker exists on disk.
func are_assets_ready() -> bool:
	for path in ASSET_MARKERS:
		if not ResourceLoader.exists(path):
			return false
	return true


## Fades to black, swaps the scene, then fades back in.
func go_to(scene_path: String) -> void:
	if _busy:
		return
	_busy = true
	get_tree().paused = false
	_overlay.visible = true
	var tween := create_tween()
	tween.tween_property(_overlay, "modulate:a", 1.0, FADE_TIME)
	await tween.finished
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("SceneFlow: could not load %s (error %d)" % [scene_path, error])
	await get_tree().process_frame
	await get_tree().process_frame
	var tween_in := create_tween()
	tween_in.tween_property(_overlay, "modulate:a", 0.0, FADE_TIME)
	await tween_in.finished
	_overlay.visible = false
	_busy = false


func begin_game() -> void:
	await go_to(WORLD_SCENE)


func return_to_menu() -> void:
	await go_to(MENU_SCENE)


func quit_game() -> void:
	save_settings_and_quit()


func save_settings_and_quit() -> void:
	GameSettings.save_settings()
	get_tree().quit()
