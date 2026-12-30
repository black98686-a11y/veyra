class_name VeyraTheme
extends RefCounted
## Shared look for every menu and HUD panel: Kenney (CC0) fonts, deep-sea blues
## with warm beacon-gold accents. Built in code so no editor theme file is needed.

const FONT_DIR: String = "res://assets/thirdparty/kenney_fonts/Fonts/"

const COLOR_GOLD: Color = Color(1.0, 0.78, 0.42)
const COLOR_GOLD_BRIGHT: Color = Color(1.0, 0.92, 0.7)
const COLOR_TEXT: Color = Color(0.94, 0.96, 0.99)
const COLOR_TEXT_DIM: Color = Color(0.68, 0.76, 0.85)
const COLOR_TEAL: Color = Color(0.45, 0.8, 0.88)
const COLOR_DANGER: Color = Color(1.0, 0.5, 0.42)
const COLOR_PANEL: Color = Color(0.035, 0.06, 0.095, 0.9)
const COLOR_PANEL_BORDER: Color = Color(1.0, 0.8, 0.45, 0.4)

static var _title_font: Font
static var _body_font: Font


static func title_font() -> Font:
	if _title_font == null:
		_title_font = _load_font("Kenney Mini Square.ttf")
	return _title_font


static func body_font() -> Font:
	if _body_font == null:
		_body_font = _load_font("Kenney Mini.ttf")
	return _body_font


static func _load_font(file_name: String) -> Font:
	var path: String = FONT_DIR + file_name
	if ResourceLoader.exists(path):
		var font := load(path) as Font
		if font != null:
			return font
	push_warning("VeyraTheme: missing font %s (run scripts/fetch_assets.sh), using engine default" % path)
	return ThemeDB.fallback_font


## Builds the base Theme used by every Control in the game.
static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font = body_font()
	theme.default_font_size = 22

	# Buttons.
	theme.set_stylebox(&"normal", &"Button", _box(Color(1.0, 1.0, 1.0, 0.045), Color(1.0, 0.82, 0.5, 0.22), 10, 18, 12))
	theme.set_stylebox(&"hover", &"Button", _box(Color(1.0, 0.78, 0.42, 0.18), Color(1.0, 0.82, 0.5, 0.75), 10, 18, 12))
	theme.set_stylebox(&"pressed", &"Button", _box(Color(1.0, 0.7, 0.3, 0.32), Color(1.0, 0.86, 0.55, 0.95), 10, 18, 12))
	theme.set_stylebox(&"focus", &"Button", _box(Color(1.0, 0.78, 0.42, 0.12), COLOR_GOLD_BRIGHT, 10, 18, 12))
	theme.set_stylebox(&"disabled", &"Button", _box(Color(1.0, 1.0, 1.0, 0.02), Color(1.0, 1.0, 1.0, 0.1), 10, 18, 12))
	theme.set_color(&"font_color", &"Button", COLOR_TEXT)
	theme.set_color(&"font_hover_color", &"Button", COLOR_GOLD_BRIGHT)
	theme.set_color(&"font_pressed_color", &"Button", Color(1.0, 0.96, 0.85))
	theme.set_color(&"font_focus_color", &"Button", COLOR_GOLD_BRIGHT)
	theme.set_color(&"font_disabled_color", &"Button", Color(0.5, 0.55, 0.62))
	theme.set_font_size(&"font_size", &"Button", 26)

	# Panels.
	theme.set_stylebox(&"panel", &"PanelContainer", _box(COLOR_PANEL, COLOR_PANEL_BORDER, 14, 26, 22))

	# Labels.
	theme.set_color(&"font_color", &"Label", COLOR_TEXT)

	# Sliders.
	theme.set_stylebox(&"slider", &"HSlider", _box(Color(1.0, 1.0, 1.0, 0.1), Color(1.0, 1.0, 1.0, 0.12), 5, 0, 0, 4))
	theme.set_stylebox(&"grabber_area", &"HSlider", _box(COLOR_GOLD, COLOR_GOLD, 5, 0, 0, 4))
	theme.set_stylebox(&"grabber_area_highlight", &"HSlider", _box(COLOR_GOLD_BRIGHT, COLOR_GOLD_BRIGHT, 5, 0, 0, 4))
	return theme


static func _box(bg: Color, border: Color, radius: int, margin_h: int, margin_v: int, border_width: int = 2) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = border
	box.set_border_width_all(border_width)
	box.set_corner_radius_all(radius)
	box.content_margin_left = float(margin_h)
	box.content_margin_right = float(margin_h)
	box.content_margin_top = float(margin_v)
	box.content_margin_bottom = float(margin_v)
	box.anti_aliasing = true
	return box


static func label(text: String, font_size: int = 22, color: Color = COLOR_TEXT, use_title_font: bool = false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override(&"font_size", font_size)
	l.add_theme_color_override(&"font_color", color)
	if use_title_font:
		l.add_theme_font_override(&"font", title_font())
	return l


static func menu_button(text: String, min_width: float = 360.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_width, 58.0)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.focus_mode = Control.FOCUS_ALL
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			AudioDirector.play_ui(&"ui_hover", -16.0)
	)
	return b


static func small_button(text: String, min_width: float = 180.0) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(min_width, 46.0)
	b.focus_mode = Control.FOCUS_ALL
	b.add_theme_font_size_override(&"font_size", 22)
	b.mouse_entered.connect(func() -> void:
		if not b.disabled:
			AudioDirector.play_ui(&"ui_hover", -16.0)
	)
	return b


## Full-rect dim layer used behind modal panels.
static func dim_layer(alpha: float = 0.62) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = Color(0.01, 0.02, 0.04, alpha)
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	return rect


## Vertical gradient used behind the main menu text (dark on the left).
static func side_shade() -> TextureRect:
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.42, 0.78, 1.0])
	gradient.colors = PackedColorArray([
		Color(0.012, 0.02, 0.04, 0.92),
		Color(0.012, 0.02, 0.04, 0.72),
		Color(0.012, 0.02, 0.04, 0.18),
		Color(0.012, 0.02, 0.04, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = gradient
	tex.fill_from = Vector2(0.0, 0.0)
	tex.fill_to = Vector2(1.0, 0.0)
	tex.width = 256
	tex.height = 8
	var rect := TextureRect.new()
	rect.texture = tex
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect
