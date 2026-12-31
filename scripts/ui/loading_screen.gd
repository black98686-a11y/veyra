class_name VeyraLoadingScreen
extends CanvasLayer
## Simple loading screen shown during area changes.

var _panel: PanelContainer
var _label: Label
var _bar: ProgressBar
var _visible: bool = false

func _ready() -> void:
	layer = 120
	_build()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)

	_panel = PanelContainer.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_panel.custom_minimum_size = Vector2(420, 0)
	root.add_child(_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 26)
	_panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	var title := VeyraTheme.label("VEYRA", 44, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	_label = VeyraTheme.label("Loading...", 22, VeyraTheme.COLOR_TEXT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_label)

	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(360, 14)
	_bar.max_value = 100.0
	_bar.value = 0.0
	_bar.show_percentage = false
	vbox.add_child(_bar)

	root.visible = false
	_panel.visible = false

func show_loading(text: String = "Loading...") -> void:
	_label.text = text
	_bar.value = 0.0
	for c in get_children():
		c.visible = true
	_visible = true

func hide_loading() -> void:
	for c in get_children():
		c.visible = false
	_visible = false

func set_progress(value: float) -> void:
	if _bar != null:
		_bar.value = clampf(value, 0.0, 100.0)
