class_name VeyraHowToPlayPanel
extends PanelContainer
## Modal "How to play" panel: story hook, goal and the control scheme.

signal closed

var _back_button: Button


func _init() -> void:
	custom_minimum_size = Vector2(860.0, 0.0)
	visible = false
	_build()


func _ready() -> void:
	theme = VeyraTheme.build()


func _build() -> void:
	var margin := MarginContainer.new()
	margin.add_theme_constant_override(&"margin_left", 38)
	margin.add_theme_constant_override(&"margin_right", 38)
	margin.add_theme_constant_override(&"margin_top", 30)
	margin.add_theme_constant_override(&"margin_bottom", 30)
	add_child(margin)

	var rows := VBoxContainer.new()
	rows.add_theme_constant_override(&"separation", 14)
	margin.add_child(rows)

	rows.add_child(VeyraTheme.label("HOW TO PLAY", 44, VeyraTheme.COLOR_GOLD_BRIGHT, true))

	var story := VeyraTheme.label(
		"Veyra was a kingdom of five beacons. When the sea rose, the beacons went dark and the land forgot its light. You are the last lantern-bearer. You wake on Emberlight Shore with one small flame and a crown-shaped lantern that no tide could put out.",
		24)
	story.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	story.custom_minimum_size = Vector2(760.0, 0.0)
	rows.add_child(story)

	rows.add_child(VeyraTheme.label("YOUR TASK", 30, VeyraTheme.COLOR_GOLD_BRIGHT, true))
	var task := VeyraTheme.label(
		"Climb the hill above the village at the end of the dirt trail and kindle Aurel's Lantern, the first of the five lost beacons. Its light drives back the dark and wakes the road to the other four.",
		24)
	task.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	task.custom_minimum_size = Vector2(760.0, 0.0)
	rows.add_child(task)

	rows.add_child(VeyraTheme.label("CONTROLS", 30, VeyraTheme.COLOR_GOLD_BRIGHT, true))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override(&"separation", 44)
	rows.add_child(columns)

	var left := VBoxContainer.new()
	left.add_theme_constant_override(&"separation", 6)
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(left)
	left.add_child(VeyraTheme.label("KEYBOARD + MOUSE", 24, VeyraTheme.COLOR_TEAL, true))
	for line in [
		"Move .......... W A S D  or  arrow keys",
		"Sprint ........ Shift",
		"Jump .......... Space",
		"Look ........... Mouse",
		"Kindle beacon ... E  (or F)",
		"Hasten time .... Hold T",
		"Pause .......... Esc",
	]:
		left.add_child(VeyraTheme.label(line, 22))

	var right := VBoxContainer.new()
	right.add_theme_constant_override(&"separation", 6)
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(right)
	right.add_child(VeyraTheme.label("GAMEPAD (XBOX STYLE)", 24, VeyraTheme.COLOR_TEAL, true))
	for line in [
		"Move .......... Left stick",
		"Sprint ........ Right bumper / L3",
		"Jump .......... A",
		"Look ........... Right stick",
		"Kindle beacon ... X",
		"Hasten time .... Back / Share",
		"Pause .......... Start",
	]:
		right.add_child(VeyraTheme.label(line, 22))

	var buttons := HBoxContainer.new()
	buttons.alignment = BoxContainer.ALIGNMENT_END
	rows.add_child(buttons)
	_back_button = VeyraTheme.small_button("Back", 160.0)
	_back_button.pressed.connect(close)
	buttons.add_child(_back_button)


func open() -> void:
	visible = true
	if _back_button != null:
		_back_button.grab_focus()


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
