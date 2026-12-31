class_name VeyraSettingsPanel
extends PanelContainer
## Modal settings panel: audio volumes, look sensitivity, invert Y, fullscreen.
## Used by both the main menu and the pause menu.

signal closed

var _rows: VBoxContainer
var _master: HSlider
var _music: HSlider
var _sfx: HSlider
var _mouse: HSlider
var _gamepad: HSlider
var _invert: CheckButton
var _fullscreen: CheckButton
var _camera_shake: CheckButton
var _motion_blur: CheckButton
var _reduced_flashing: CheckButton
var _ui_scale: HSlider
var _mouse_value: Label
var _gamepad_value: Label
var _back_button: Button
var _first_control: Control


func _init() -> void:
	custom_minimum_size = Vector2(720.0, 0.0)
	visible = false
	_build()


func _ready() -> void:
	theme = VeyraTheme.build()


func _build() -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 34)
	margin.add_theme_constant_override(&"margin_right", 34)
	margin.add_theme_constant_override(&"margin_top", 28)
	margin.add_theme_constant_override(&"margin_bottom", 28)
	add_child(margin)

	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override(&"separation", 14)
	margin.add_child(_rows)

	var title := VeyraTheme.label("SETTINGS", 44, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	_rows.add_child(title)

	_master = _add_slider_row("Master volume", 0.0, 1.0, 0.01, func(v: float) -> void:
		GameSettings.master_volume = v
		GameSettings.commit()
	)
	_music = _add_slider_row("Music volume", 0.0, 1.0, 0.01, func(v: float) -> void:
		GameSettings.music_volume = v
		GameSettings.commit()
	)
	_sfx = _add_slider_row("Sound effects", 0.0, 1.0, 0.01, func(v: float) -> void:
		GameSettings.sfx_volume = v
		GameSettings.commit()
		AudioDirector.play_ui(&"ui_click", -8.0)
	)

	var controls_title := VeyraTheme.label("CONTROLS", 30, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	_rows.add_child(controls_title)

	_mouse = _add_slider_row("Mouse sensitivity", 0.0006, 0.006, 0.0001, func(v: float) -> void:
		GameSettings.mouse_sensitivity = v
		GameSettings.commit()
		_update_value_labels()
	)
	_mouse_value = _rows.get_child(_rows.get_child_count() - 1).get_node("Value") as Label

	_gamepad = _add_slider_row("Gamepad sensitivity", 0.8, 6.0, 0.1, func(v: float) -> void:
		GameSettings.gamepad_sensitivity = v
		GameSettings.commit()
		_update_value_labels()
	)
	_gamepad_value = _rows.get_child(_rows.get_child_count() - 1).get_node("Value") as Label

	_invert = _add_toggle_row("Invert Y axis", func(on: bool) -> void:
		GameSettings.invert_y = on
		GameSettings.commit()
	)
	_fullscreen = _add_toggle_row("Fullscreen", func(on: bool) -> void:
		GameSettings.fullscreen = on
		GameSettings.commit()
	)

	var accessibility_title := VeyraTheme.label("ACCESSIBILITY", 30, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	_rows.add_child(accessibility_title)

	_camera_shake = _add_toggle_row("Camera shake", func(on: bool) -> void:
		GameSettings.camera_shake = on
		GameSettings.commit()
	)
	_motion_blur = _add_toggle_row("Motion blur", func(on: bool) -> void:
		GameSettings.motion_blur = on
		GameSettings.commit()
	)
	_reduced_flashing = _add_toggle_row("Reduced flashing", func(on: bool) -> void:
		GameSettings.reduced_flashing = on
		GameSettings.commit()
	)
	_ui_scale = _add_slider_row("UI scale", 0.8, 1.5, 0.05, func(v: float) -> void:
		GameSettings.ui_scale = v
		GameSettings.commit()
	)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 8.0)
	_rows.add_child(spacer)

	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override(&"separation", 16)
	buttons.alignment = BoxContainer.ALIGNMENT_END
	_rows.add_child(buttons)

	var reset := VeyraTheme.small_button("Reset defaults", 220.0)
	reset.pressed.connect(func() -> void:
		GameSettings.reset_to_defaults()
		_sync_from_settings()
		AudioDirector.play_ui(&"ui_click", -8.0)
	)
	buttons.add_child(reset)

	_back_button = VeyraTheme.small_button("Back", 160.0)
	_back_button.pressed.connect(func() -> void:
		close()
	)
	buttons.add_child(_back_button)
	_first_control = _master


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


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _sync_from_settings() -> void:
	_master.value = GameSettings.master_volume
	_music.value = GameSettings.music_volume
	_sfx.value = GameSettings.sfx_volume
	_mouse.value = GameSettings.mouse_sensitivity
	_gamepad.value = GameSettings.gamepad_sensitivity
	_invert.button_pressed = GameSettings.invert_y
	_fullscreen.button_pressed = GameSettings.fullscreen
	_camera_shake.button_pressed = GameSettings.camera_shake
	_motion_blur.button_pressed = GameSettings.motion_blur
	_reduced_flashing.button_pressed = GameSettings.reduced_flashing
	_ui_scale.value = GameSettings.ui_scale
	_update_value_labels()


func _update_value_labels() -> void:
	if _mouse_value != null:
		_mouse_value.text = "%d%%" % int(round(GameSettings.mouse_sensitivity / GameSettings.DEFAULT_SENSITIVITY * 100.0))
	if _gamepad_value != null:
		_gamepad_value.text = "%.1fx" % (GameSettings.gamepad_sensitivity / GameSettings.DEFAULT_GAMEPAD_SENSITIVITY)


func _add_slider_row(label_text: String, min_value: float, max_value: float, step: float, on_change: Callable) -> HSlider:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 16)
	var name_label := VeyraTheme.label(label_text, 24)
	name_label.custom_minimum_size = Vector2(250.0, 0.0)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)

	var slider := HSlider.new()
	slider.min_value = min_value
	slider.max_value = max_value
	slider.step = step
	slider.custom_minimum_size = Vector2(280.0, 30.0)
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(on_change)
	row.add_child(slider)

	var value_label := VeyraTheme.label("", 22, VeyraTheme.COLOR_TEXT_DIM)
	value_label.name = "Value"
	value_label.custom_minimum_size = Vector2(78.0, 0.0)
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(value_label)
	slider.value_changed.connect(func(v: float) -> void:
		value_label.text = "%d%%" % int(round(v * 100.0))
	)
	_rows.add_child(row)
	return slider


func _add_toggle_row(label_text: String, on_change: Callable) -> CheckButton:
	var row := HBoxContainer.new()
	row.add_theme_constant_override(&"separation", 16)
	var name_label := VeyraTheme.label(label_text, 24)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	var toggle := CheckButton.new()
	toggle.focus_mode = Control.FOCUS_ALL
	toggle.toggled.connect(on_change)
	row.add_child(toggle)
	_rows.add_child(row)
	return toggle
