extends Control
## Title screen of Veyra: The Sunken Crown.
## The 3D backdrop (an instance of the world scene in preview mode) renders behind
## this UI; the menu itself is built in code and works with mouse and gamepad.

var _buttons: Array[Button] = []
var _begin_button: Button
var _settings_panel: VeyraSettingsPanel
var _howto_panel: VeyraHowToPlayPanel
var _modal_root: Control
var _warning: PanelContainer


func _ready() -> void:
	theme = VeyraTheme.build()
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = false
	_build_ui()
	if not SceneFlow.are_assets_ready():
		_show_asset_warning()
	if _begin_button != null:
		_begin_button.grab_focus()


func _build_ui() -> void:
	var shade := VeyraTheme.side_shade()
	add_child(shade)

	# Left column: title, tagline, menu.
	var column := VBoxContainer.new()
	column.name = "MenuColumn"
	column.anchor_left = 0.0
	column.anchor_top = 0.0
	column.anchor_right = 0.0
	column.anchor_bottom = 1.0
	column.offset_left = 84.0
	column.offset_right = 700.0
	column.offset_top = 0.0
	column.offset_bottom = -96.0
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override(&"separation", 6)
	add_child(column)

	var title := VeyraTheme.label("VEYRA", 150, Color(1.0, 0.94, 0.82), true)
	title.add_theme_color_override(&"font_shadow_color", Color(0.0, 0.0, 0.0, 0.55))
	title.add_theme_constant_override(&"shadow_offset_x", 4)
	title.add_theme_constant_override(&"shadow_offset_y", 6)
	title.add_theme_constant_override(&"shadow_outline_size", 10)
	column.add_child(title)

	var subtitle := VeyraTheme.label("T H E   S U N K E N   C R O W N", 38, VeyraTheme.COLOR_GOLD, true)
	column.add_child(subtitle)

	var tagline := VeyraTheme.label("The kingdom sank. Its light did not drown.", 26, VeyraTheme.COLOR_TEXT)
	column.add_child(tagline)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0.0, 34.0)
	column.add_child(spacer)

	_begin_button = _add_menu_button(column, "Begin Journey")
	_begin_button.pressed.connect(_on_begin_pressed)
	_add_menu_button(column, "Settings").pressed.connect(_on_settings_pressed)
	_add_menu_button(column, "How to play").pressed.connect(_on_howto_pressed)
	_add_menu_button(column, "Quit").pressed.connect(_on_quit_pressed)

	# Footer: controls reminder + version.
	var footer := VBoxContainer.new()
	footer.anchor_left = 0.0
	footer.anchor_top = 1.0
	footer.anchor_right = 1.0
	footer.anchor_bottom = 1.0
	footer.offset_left = 84.0
	footer.offset_right = -64.0
	footer.offset_top = -78.0
	footer.offset_bottom = -26.0
	footer.add_theme_constant_override(&"separation", 2)
	add_child(footer)

	var controls_text := "WASD / Left stick: move   ·   Mouse / Right stick: look   ·   Space / A: jump   ·   E / X: kindle the beacon"
	if DisplayServer.get_name() == "headless":
		controls_text = "Assets loaded.  Press Begin Journey to play."
	footer.add_child(VeyraTheme.label(controls_text, 20, Color(0.86, 0.9, 0.95, 0.9)))

	var version_row := HBoxContainer.new()
	footer.add_child(version_row)
	version_row.add_child(VeyraTheme.label("v0.1.0  ·  Stage 0: Emberlight Shore  ·  Godot %s" % Engine.get_version_info().get("string", "4"), 18, VeyraTheme.COLOR_TEXT_DIM))
	if has_node("/root/SaveManager"):
		var sm = get_node("/root/SaveManager")
		for slot in 3:
			var d = sm.load_slot(slot)
			if d.get("game_finished", false):
				version_row.add_child(VeyraTheme.label("  ·  Crown Raised", 18, VeyraTheme.COLOR_GOLD_BRIGHT))
				break

	# Modal layer for Settings / How to play.
	_modal_root = Control.new()
	_modal_root.name = "Modals"
	_modal_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modal_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_modal_root)

	_settings_panel = VeyraSettingsPanel.new()
	_settings_panel.name = "SettingsPanel"
	_settings_panel.closed.connect(_on_modal_closed)
	_modal_root.add_child(_settings_panel)

	_howto_panel = VeyraHowToPlayPanel.new()
	_howto_panel.name = "HowToPlayPanel"
	_howto_panel.closed.connect(_on_modal_closed)
	_modal_root.add_child(_howto_panel)

	_center_modal(_settings_panel)
	_center_modal(_howto_panel)


func _add_menu_button(parent: Control, text: String) -> Button:
	var button := VeyraTheme.menu_button(text)
	button.pressed.connect(func() -> void:
		AudioDirector.play_ui(&"ui_click", -6.0)
	)
	parent.add_child(button)
	_buttons.append(button)
	return button


func _center_modal(panel: Control) -> void:
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH


func _show_asset_warning() -> void:
	_warning = PanelContainer.new()
	_warning.name = "AssetWarning"
	var style := VeyraTheme._box(Color(0.25, 0.06, 0.05, 0.92), VeyraTheme.COLOR_DANGER, 10, 20, 16)
	_warning.add_theme_stylebox_override(&"panel", style)
	_warning.anchor_left = 1.0
	_warning.anchor_right = 1.0
	_warning.anchor_top = 0.0
	_warning.offset_left = -560.0
	_warning.offset_right = -36.0
	_warning.offset_top = 36.0
	var text := VeyraTheme.label("Third-party assets are missing.\nRun  bash scripts/fetch_assets.sh  in the project folder, then start the game again.", 22, Color(1.0, 0.9, 0.86))
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_warning.add_child(text)
	add_child(_warning)


func _set_modal(panel: Control) -> void:
	for b in _buttons:
		b.disabled = true
	_settings_panel.visible = false
	_howto_panel.visible = false
	panel.visible = true
	if panel is VeyraSettingsPanel:
		(panel as VeyraSettingsPanel).open()
	elif panel is VeyraHowToPlayPanel:
		(panel as VeyraHowToPlayPanel).open()


func _on_modal_closed() -> void:
	for b in _buttons:
		b.disabled = false
	if _begin_button != null:
		_begin_button.grab_focus()


func _on_begin_pressed() -> void:
	if not SceneFlow.are_assets_ready():
		AudioDirector.play_ui(&"ui_error", -6.0)
		if _warning != null:
			_warning.visible = true
		return
	AudioDirector.play_ui(&"ui_confirm", -5.0)
	_begin_button.disabled = true
	SceneFlow.begin_game()


func _on_settings_pressed() -> void:
	_set_modal(_settings_panel)


func _on_howto_pressed() -> void:
	_set_modal(_howto_panel)


func _on_quit_pressed() -> void:
	AudioDirector.play_ui(&"ui_back", -6.0)
	SceneFlow.quit_game()
