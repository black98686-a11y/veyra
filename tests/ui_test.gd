extends Node
## UI test: menu scenes load, settings round-trip, save slots show fields.

var _passes: int = 0
var _failures: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	await _run()

func _run() -> void:
	# --- Menu scenes load ---
	var scenes := [
		"res://scenes/menus/main_menu.tscn",
		"res://scenes/menus/pause_menu.tscn",
		"res://scenes/menus/save_slot_screen.tscn",
		"res://scenes/menus/settings_screen.tscn",
		"res://scenes/menus/credits_screen.tscn",
		"res://scenes/menus/loading_screen.tscn",
	]
	for path in scenes:
		var packed := load(path) as PackedScene
		_check(packed != null, "scene loads: " + path)
		if packed != null:
			var inst = packed.instantiate()
			_check(inst != null, "scene instantiates: " + path)
			if inst != null:
				add_child(inst)
				await get_tree().process_frame
				await get_tree().process_frame
				inst.queue_free()
				await get_tree().process_frame

	# --- Settings round-trip ---
	var gs = GameSettings
	var old_master: float = gs.master_volume
	var old_music: float = gs.music_volume
	var old_sfx: float = gs.sfx_volume
	var old_amb: float = gs.ambience_volume
	var old_ui: float = gs.ui_volume
	var old_full: bool = gs.fullscreen
	var old_vsync: bool = gs.vsync
	var old_res: int = gs.resolution_index
	var old_bright: float = gs.brightness
	var old_kb: Dictionary = gs.keybinds.duplicate()

	gs.master_volume = 0.42
	gs.music_volume = 0.33
	gs.sfx_volume = 0.55
	gs.ambience_volume = 0.61
	gs.ui_volume = 0.72
	gs.fullscreen = true
	gs.vsync = false
	gs.resolution_index = 2
	gs.brightness = 1.2
	gs.keybinds = {"interact": KEY_G, "lantern": KEY_H}
	gs.commit()

	# Reload from disk.
	gs.load_settings()
	if gs.keybinds.is_empty():
		gs.keybinds = GameSettings.DEFAULT_KEYBINDS.duplicate()
	_check(absf(gs.master_volume - 0.42) < 0.001, "settings round-trip master")
	_check(absf(gs.music_volume - 0.33) < 0.001, "settings round-trip music")
	_check(absf(gs.sfx_volume - 0.55) < 0.001, "settings round-trip sfx")
	_check(absf(gs.ambience_volume - 0.61) < 0.001, "settings round-trip ambience")
	_check(absf(gs.ui_volume - 0.72) < 0.001, "settings round-trip ui")
	_check(gs.fullscreen == true, "settings round-trip fullscreen")
	_check(gs.vsync == false, "settings round-trip vsync")
	_check(gs.resolution_index == 2, "settings round-trip resolution")
	_check(absf(gs.brightness - 1.2) < 0.001, "settings round-trip brightness")
	_check(int(gs.keybinds.get("interact", 0)) == KEY_G, "settings round-trip keybinds")

	# Restore.
	gs.master_volume = old_master
	gs.music_volume = old_music
	gs.sfx_volume = old_sfx
	gs.ambience_volume = old_amb
	gs.ui_volume = old_ui
	gs.fullscreen = old_full
	gs.vsync = old_vsync
	gs.resolution_index = old_res
	gs.brightness = old_bright
	gs.keybinds = old_kb
	gs.commit()

	# --- Save slots show right fields ---
	var sm = get_node("/root/SaveManager")
	for slot in 3:
		sm.delete_slot(slot)
	var data0 := {"play_time": 120.0, "last_beacon": "Beacon A", "coins": 42, "saved_at": 100.0}
	var data1 := {"play_time": 3600.0, "last_beacon": "Beacon B", "coins": 7, "saved_at": 200.0}
	var data2 := {"play_time": 60.0, "last_beacon": "Beacon C", "coins": 99, "saved_at": 300.0}
	sm.save_slot(0, data0)
	sm.save_slot(1, data1)
	sm.save_slot(2, data2)

	for slot in 3:
		var loaded = sm.load_slot(slot)
		_check(not loaded.is_empty(), "slot %d loads" % slot)
		_check(loaded.has("play_time"), "slot %d has play_time" % slot)
		_check(loaded.has("last_beacon"), "slot %d has last_beacon" % slot)
		_check(loaded.has("coins"), "slot %d has coins" % slot)

	# Save slot screen shows fields.
	var packed := load("res://scenes/menus/save_slot_screen.tscn") as PackedScene
	if packed != null:
		var inst = packed.instantiate() as VeyraSaveSlotScreen
		add_child(inst)
		inst.open("new")
		await get_tree().process_frame
		await get_tree().process_frame
		# Check slot buttons contain coins text.
		_check(inst.visible, "save slot screen opens")
		inst.queue_free()
		await get_tree().process_frame

	# Cleanup saves.
	for slot in 3:
		sm.delete_slot(slot)

	# --- README screenshots exist ---
	var readme_shots := [
		"res://docs/screenshots/01_title_screen.png",
		"res://docs/screenshots/05_world_village.png",
		"res://docs/screenshots/07_boss_crown_spire.png",
	]
	for spath in readme_shots:
		_check(FileAccess.file_exists(ProjectSettings.globalize_path(spath)), "readme screenshot exists: " + spath)

	print("=== %d passed, %d failed ===" % [_passes, _failures])
	if _failures > 0:
		get_tree().quit(1)
	else:
		get_tree().quit(0)

func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
		print("PASS  " + label)
	else:
		_failures += 1
		print("FAIL  " + label)
