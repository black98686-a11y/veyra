class_name VeyraSettingsPanel
extends PanelContainer
## Tabbed settings panel: Audio, Video, Controls. Used by main menu and pause menu.

signal closed

var _tabs: TabContainer
var _back_button: Button
var _first_control: Control

# Audio
var _master: HSlider
var _music: HSlider
var _sfx: HSlider
var _ambience: HSlider
var _ui_vol: HSlider

# Video
var _fullscreen: CheckButton
var _vsync: CheckButton
var _resolution: OptionButton
var _brightness: HSlider

# Controls
var _remap_buttons: Dictionary = {}
var _capturing_action: StringName = &""
var _capture_button: Button = null

func _init() -> void:
	custom_minimum_size = Vector2(760.0, 0.0)
	visible = false
	_build()

func _ready() -> void:
	theme = VeyraTheme.build()

func _build() -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 28)
	margin.add_theme_constant_override("margin_right", 28)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := VeyraTheme.label("SETTINGS", 40, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	vbox.add_child(title)

	_tabs = TabContainer.new()
	_tabs.custom_minimum_size = Vector2(700, 420)
	vbox.add_child(_tabs)

	_build_audio_tab()
	_build_video_tab()
	_build_controls_tab()

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 16)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(buttons)

	var reset := VeyraTheme.small_button("Reset defaults", 200.0)
	reset.pressed.connect(func() -> void:
		GameSettings.reset_to_defaults()
		_sync_from_settings()
		AudioDirector.play_ui(&"ui_click", -8.0)
	)
	buttons.add_child(reset)

	_back_button = VeyraTheme.small_button("Back", 160.0)
	_back_button.pressed.connect(func() -> void: close())
	buttons.add_child(_back_button)
	_first_control = _master

func _build_audio_tab() -> void:
	var tab := VBoxContainer.new()
	tab.name = "Audio"
	tab.add_theme_constant_override("separation", 12)
	_tabs.add_child(tab)

	_master = _add_slider(tab, "Master volume", 0.0, 1.0, 0.01, func(v): GameSettings.master_volume = v; GameSettings.commit())
	_music = _add_slider(tab, "Music volume", 0.0, 1.0, 0.01, func(v): GameSettings.music_volume = v; GameSettings.commit())
	_sfx = _add_slider(tab, "Sound effects", 0.0, 1.0, 0.01, func(v): GameSettings.sfx_volume = v; GameSettings.commit(); AudioDirector.play_ui(&"ui_click", -8.0))
	_ambience = _add_slider(tab, "Ambience volume", 0.0, 1.0, 0.01, func(v): GameSettings.ambience_volume = v; GameSettings.commit())
	_ui_vol = _add_slider(tab, "UI volume", 0.0, 1.0, 0.01, func(v): GameSettings.ui_volume = v; GameSettings.commit())

	var test_btn := VeyraTheme.small_button("Play test sound", 220.0)
	test_btn.pressed.connect(func() -> void: AudioDirector.play_ui(&"ui_confirm", -4.0))
	tab.add_child(test_btn)

func _build_video_tab() -> void:
	var tab := VBoxContainer.new()
	tab.name = "Video"
	tab.add_theme_constant_override("separation", 12)
	_tabs.add_child(tab)

	_fullscreen = _add_toggle(tab, "Fullscreen", func(on): GameSettings.fullscreen = on; GameSettings.commit())
	_vsync = _add_toggle(tab, "VSync", func(on): GameSettings.vsync = on; GameSettings.commit())

	var res_row := HBoxContainer.new()
	res_row.add_theme_constant_override("separation", 16)
	res_row.add_child(VeyraTheme.label("Resolution", 24))
	_resolution = OptionButton.new()
	for i in GameSettings.RESOLUTIONS.size():
		var r: Vector2i = GameSettings.RESOLUTIONS[i]
		_resolution.add_item("%d x %d" % [r.x, r.y])
	_resolution.item_selected.connect(func(idx): GameSettings.resolution_index = idx; GameSettings.commit())
	res_row.add_child(_resolution)
	tab.add_child(res_row)

	_brightness = _add_slider(tab, "Brightness", 0.3, 1.5, 0.05, func(v): GameSettings.brightness = v; GameSettings.commit())

func _build_controls_tab() -> void:
	var tab := VBoxContainer.new()
	tab.name = "Controls"
	tab.add_theme_constant_override("separation", 12)
	_tabs.add_child(tab)

	var actions := [
		["move_forward", "Move forward"],
		["move_back", "Move back"],
		["move_left", "Move left"],
		["move_right", "Move right"],
		["attack_light", "Attack"],
		["attack_heavy", "Heavy attack"],
		["block", "Block"],
		["dodge", "Dodge"],
		["interact", "Interact"],
		["lantern", "Lantern"],
	]
	for a in actions:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 16)
		var lbl := VeyraTheme.label(a[1], 22)
		lbl.custom_minimum_size = Vector2(200, 0)
		row.add_child(lbl)
		var btn := VeyraTheme.small_button("Key", 160.0)
		btn.pressed.connect(_start_remap.bind(StringName(a[0]), btn))
		row.add_child(btn)
		_remap_buttons[StringName(a[0])] = btn
		tab.add_child(row)

	# Gamepad display
	tab.add_child(VeyraTheme.label("Gamepad buttons", 24, VeyraTheme.COLOR_GOLD_BRIGHT, true))
	var gp := VeyraTheme.label("A jump  ·  X interact  ·  B dodge  ·  Y heavy  ·  LB block  ·  RB attack", 20, VeyraTheme.COLOR_TEXT_DIM)
	gp.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tab.add_child(gp)

func _start_remap(action: StringName, btn: Button) -> void:
	if _capturing_action != &"":
		return
	_capturing_action = action
	_capture_button = btn
	btn.text = "Press a key..."
	AudioDirector.play_ui(&"ui_click", -8.0)

func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if _capturing_action != &"":
		if event is InputEventKey and event.pressed:
			var code: int = event.physical_keycode
			GameSettings.keybinds[_capturing_action] = code
			GameSettings.apply_keybinds()
			GameSettings.commit()
			if _capture_button != null:
				_capture_button.text = OS.get_keycode_string(code)
			_capturing_action = &""
			_capture_button = null
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed(&"ui_cancel"):
		if _tabs != null:
			# if a remap in progress cancel it
			if _capturing_action != &"":
				_capturing_action = &""
				if _capture_button != null:
					_capture_button.text = "Key"
				_capture_button = null
				get_viewport().set_input_as_handled()
				return
		get_viewport().set_input_as_handled()
		close()

func open() -> void:
	_sync_from_settings()
	visible = true
	if _first_control != null:
		_first_control.grab_focus()

func close() -> void:
	if not visible:
		return
	visible = false
	AudioDirector.play_ui(&"ui_back", -6.0)
	closed.emit()

func _sync_from_settings() -> void:
	_master.value = GameSettings.master_volume
	_music.value = GameSettings.music_volume
	_sfx.value = GameSettings.sfx_volume
	_ambience.value = GameSettings.ambience_volume
	_ui_vol.value = GameSettings.ui_volume
	_fullscreen.button_pressed = GameSettings.fullscreen
	_vsync.button_pressed = GameSettings.vsync
	_resolution.selected = GameSettings.resolution_index
	_brightness.value = GameSettings.brightness
	for action in _remap_buttons.keys():
		var btn: Button = _remap_buttons[action]
		var code: int = int(GameSettings.keybinds.get(action, 0))
		btn.text = OS.get_keycode_string(code) if code != 0 else "Key"

func _add_slider(parent: Control, label_text: String, min_v: float, max_v: float, step: float, on_change: Callable) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var name_label := VeyraTheme.label(label_text, 22)
	name_label.custom_minimum_size = Vector2(230.0, 0.0)
	row.add_child(name_label)
	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step
	slider.custom_minimum_size = Vector2(260.0, 30.0)
	slider.value_changed.connect(on_change)
	row.add_child(slider)
	var value_label := VeyraTheme.label("", 20, VeyraTheme.COLOR_TEXT_DIM)
	value_label.custom_minimum_size = Vector2(60.0, 0.0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)
	slider.value_changed.connect(func(v: float) -> void:
		value_label.text = "%d%%" % int(round(v * 100.0)) if max_v <= 1.5 else "%.2f" % v
	)
	parent.add_child(row)
	return slider

func _add_toggle(parent: Control, label_text: String, on_change: Callable) -> CheckButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var name_label := VeyraTheme.label(label_text, 22)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	var toggle := CheckButton.new()
	toggle.focus_mode = Control.FOCUS_ALL
	toggle.toggled.connect(on_change)
	row.add_child(toggle)
	parent.add_child(row)
	return toggle
