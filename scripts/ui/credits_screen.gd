class_name VeyraCreditsScreen
extends Control
## Credits screen listing every asset credit from CREDITS.md.

signal closed

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()

func _ready() -> void:
	theme = VeyraTheme.build()

func _build() -> void:
	add_child(VeyraTheme.dim_layer(0.85))

	var scroll := ScrollContainer.new()
	scroll.set_anchors_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 80
	scroll.offset_right = -80
	scroll.offset_top = 60
	scroll.offset_bottom = -60
	add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(vbox)

	var title := VeyraTheme.label("CREDITS", 48, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 12)
	vbox.add_child(spacer)

	var credits := [
		"Veyra: The Sunken Crown",
		"",
		"Engine: Godot 4.8 (MIT)",
		"",
		"Third-party assets (all CC0 1.0):",
		"Kenney (kenney.nl) - Nature Kit, Castle Kit, Fantasy Town Kit, RPG Audio, Interface Sounds, UI Audio, Kenney Fonts",
		"Kay Lousberg / KayKit - Adventurers Character Pack 1.0",
		"Poly Haven - leafy_grass, forest_ground_04, coast_sand_01, cliff_side textures",
		"",
		"Generated audio: tools/gen_audio.py (original work, MIT)",
		"",
		"Original code, scenes, shaders, docs: MIT (see LICENSE)",
		"",
		"See CREDITS.md for full source URLs and licences.",
	]
	for line in credits:
		var lbl := VeyraTheme.label(line, 22, VeyraTheme.COLOR_TEXT)
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vbox.add_child(lbl)

	var back := VeyraTheme.small_button("Back", 160.0)
	back.pressed.connect(func() -> void: close())
	vbox.add_child(back)

func open() -> void:
	visible = true
	if get_child_count() > 0:
		pass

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
