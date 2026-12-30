class_name VeyraPauseMenu
extends Control
## Pause overlay with Resume, Settings, Return to menu and Quit.

signal resume_requested
signal menu_requested
signal quit_requested

var _resume_button: Button
var _settings_button: Button
var _menu_button: Button
var _quit_button: Button
var _settings_panel: VeyraSettingsPanel
var _buttons: Array[Button] = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()


func _ready() -> void:
	theme = VeyraTheme.build()


func _build() -> void:
	add_child(VeyraTheme.dim_layer(0.66))

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size = Vector2(520.0, 0.0)
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 36)
	margin.add_theme_constant_override(&"margin_right", 36)
	margin.add_theme_constant_override(&"margin_top", 30)
	margin.add_theme_constant_override(&"margin_bottom", 30)
	panel.add_child(margin)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 12)
	margin.add_child(rows)

	var title := VeyraTheme.label("PAUSED", 48, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(title)

	var subtitle := VeyraTheme.label("Emberlight Shore", 24, VeyraTheme.COLOR_TEXT_DIM)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(subtitle)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 10.0)
	rows.add_child(spacer)

	_resume_button = _add_button(rows, "Resume")
	_resume_button.pressed.connect(func() -> void: resume_requested.emit())
	_settings_button = _add_button(rows, "Settings")
	_settings_button.pressed.connect(_open_settings)
	_menu_button = _add_button(rows, "Return to menu")
	_menu_button.pressed.connect(func() -> void:
		_confirm_or_emit_menu()
	)
	_quit_button = _add_button(rows, "Quit to desktop")
	_quit_button.pressed.connect(func() -> void: quit_requested.emit())

	var hint := VeyraTheme.label("Hold T / Back to hasten the passing of time.", 20, VeyraTheme.COLOR_TEXT_DIM)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rows.add_child(hint)

	_settings_panel = VeyraSettingsPanel.new()
	_settings_panel.name = "PauseSettings"
	_settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	_settings_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_settings_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_settings_panel.closed.connect(_on_settings_closed)
	add_child(_settings_panel)


func _add_button(parent: Control, text: String) -> Button:
	var button := VeyraTheme.menu_button(text)
	button.alignment = HORIZONTAL_ALIGNMENT_CENTER
	button.custom_minimum_size = Vector2(420.0, 56.0)
	button.pressed.connect(func() -> void: AudioDirector.play_ui(&"ui_click", -6.0))
	parent.add_child(button)
	_buttons.append(button)
	return button


func open() -> void:
	visible = true
	_settings_panel.visible = false
	_set_buttons_enabled(true)
	if _resume_button != null:
		_resume_button.grab_focus()


func _open_settings() -> void:
	_set_buttons_enabled(false)
	_settings_panel.open()


func _on_settings_closed() -> void:
	_set_buttons_enabled(true)
	if _resume_button != null:
		_resume_button.grab_focus()


func _set_buttons_enabled(enabled: bool) -> void:
	for b in _buttons:
		b.disabled = not enabled


func _confirm_or_emit_menu() -> void:
	AudioDirector.play_ui(&"ui_back", -6.0)
	menu_requested.emit()


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if _settings_panel.visible:
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		resume_requested.emit()
