class_name VeyraHud
extends CanvasLayer
## In-game HUD: quest card, beacon counter, clock, interaction prompt, toasts and
## the pause overlay. Runs with PROCESS_MODE_ALWAYS so pause input still works.

signal pause_changed(paused: bool)

const TOTAL_BEACONS: int = 5

var objective_label: Label
var beacons_label: Label
var clock_label: Label
var phase_label: Label
var prompt_panel: PanelContainer
var prompt_label: Label
var toast_label: Label
var hint_label: Label
var pause_menu: VeyraPauseMenu

var is_paused: bool = false
var _toast_tween: Tween
var _prompt_visible: bool = false


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()


func _build() -> void:
	var root := Control.new()
	root.name = "HudRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = VeyraTheme.build()
	add_child(root)

	# --- Quest card (top-left) ---
	var quest_card := PanelContainer.new()
	quest_card.name = "QuestCard"
	quest_card.anchor_left = 0.0
	quest_card.anchor_top = 0.0
	quest_card.anchor_right = 0.0
	quest_card.anchor_bottom = 0.0
	quest_card.offset_left = 32.0
	quest_card.offset_top = 28.0
	quest_card.offset_right = 520.0
	quest_card.offset_bottom = 160.0
	quest_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(quest_card)

	var quest_rows := VBoxContainer.new()
	quest_rows.add_theme_constant_override(&"separation", 4)
	quest_card.add_child(quest_rows)
	quest_rows.add_child(VeyraTheme.label("CURRENT QUEST", 18, VeyraTheme.COLOR_GOLD, true))
	objective_label = VeyraTheme.label("Climb the beacon hill and kindle Aurel's Lantern.", 24)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.custom_minimum_size = Vector2(430.0, 0.0)
	quest_rows.add_child(objective_label)
	beacons_label = VeyraTheme.label("Beacons restored  0 / 5", 20, VeyraTheme.COLOR_TEAL)
	quest_rows.add_child(beacons_label)

	# --- Clock (top-right) ---
	var clock_card := PanelContainer.new()
	clock_card.name = "ClockCard"
	clock_card.anchor_left = 1.0
	clock_card.anchor_top = 0.0
	clock_card.anchor_right = 1.0
	clock_card.anchor_bottom = 0.0
	clock_card.offset_left = -226.0
	clock_card.offset_top = 28.0
	clock_card.offset_right = -32.0
	clock_card.offset_bottom = 108.0
	clock_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	clock_card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(clock_card)

	var clock_rows := VBoxContainer.new()
	clock_rows.alignment = BoxContainer.ALIGNMENT_CENTER
	clock_rows.add_theme_constant_override(&"separation", 0)
	clock_card.add_child(clock_rows)
	clock_label = VeyraTheme.label("17:00", 40, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_rows.add_child(clock_label)
	phase_label = VeyraTheme.label("Afternoon", 20, VeyraTheme.COLOR_TEXT_DIM)
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_rows.add_child(phase_label)

	# --- Interaction prompt (bottom-center) ---
	prompt_panel = PanelContainer.new()
	prompt_panel.name = "Prompt"
	prompt_panel.anchor_left = 0.5
	prompt_panel.anchor_top = 1.0
	prompt_panel.anchor_right = 0.5
	prompt_panel.anchor_bottom = 1.0
	prompt_panel.offset_left = -260.0
	prompt_panel.offset_right = 260.0
	prompt_panel.offset_top = -150.0
	prompt_panel.offset_bottom = -92.0
	prompt_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	prompt_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	prompt_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	prompt_panel.add_theme_stylebox_override(&"panel", VeyraTheme._box(Color(0.05, 0.035, 0.02, 0.86), VeyraTheme.COLOR_GOLD, 12, 26, 14))
	root.add_child(prompt_panel)
	prompt_label = VeyraTheme.label("[E]  Kindle the beacon", 28, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_panel.add_child(prompt_label)
	prompt_panel.visible = false

	# --- Toast (top-center) ---
	toast_label = VeyraTheme.label("", 30, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	toast_label.name = "Toast"
	toast_label.anchor_left = 0.0
	toast_label.anchor_top = 0.0
	toast_label.anchor_right = 1.0
	toast_label.anchor_bottom = 0.0
	toast_label.offset_top = 150.0
	toast_label.offset_bottom = 200.0
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_color_override(&"font_shadow_color", Color(0.0, 0.0, 0.0, 0.8))
	toast_label.add_theme_constant_override(&"shadow_offset_x", 2)
	toast_label.add_theme_constant_override(&"shadow_offset_y", 3)
	toast_label.add_theme_constant_override(&"shadow_outline_size", 8)
	toast_label.modulate.a = 0.0
	toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(toast_label)

	# --- Controls hint (bottom-left) ---
	hint_label = VeyraTheme.label("WASD move  ·  Shift sprint  ·  Space jump  ·  Mouse look  ·  E kindle  ·  Hold T hasten time  ·  Esc pause", 18, Color(0.86, 0.9, 0.95, 0.72))
	hint_label.anchor_left = 0.0
	hint_label.anchor_top = 1.0
	hint_label.anchor_right = 1.0
	hint_label.anchor_bottom = 1.0
	hint_label.offset_left = 32.0
	hint_label.offset_top = -40.0
	hint_label.offset_bottom = -14.0
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hint_label)

	# --- Pause overlay ---
	pause_menu = VeyraPauseMenu.new()
	pause_menu.name = "PauseMenu"
	root.add_child(pause_menu)
	pause_menu.resume_requested.connect(func() -> void: set_paused(false))
	pause_menu.menu_requested.connect(_on_menu_requested)
	pause_menu.quit_requested.connect(func() -> void:
		AudioDirector.play_ui(&"ui_back", -6.0)
		SceneFlow.quit_game()
	)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		if is_paused and pause_menu.visible and pause_menu._settings_panel.visible:
			return  # the settings panel handles ui_cancel itself
		get_viewport().set_input_as_handled()
		set_paused(not is_paused)


func set_paused(paused: bool) -> void:
	if is_paused == paused:
		return
	is_paused = paused
	get_tree().paused = paused
	if paused:
		AudioDirector.play_ui(&"ui_click", -8.0)
		pause_menu.open()
		_apply_pause_mouse(true)
	else:
		AudioDirector.play_ui(&"ui_back", -8.0)
		pause_menu.visible = false
		_apply_pause_mouse(false)
	pause_changed.emit(paused)


func _apply_pause_mouse(paused: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED


func _on_menu_requested() -> void:
	is_paused = false
	get_tree().paused = false
	pause_menu.visible = false
	pause_changed.emit(false)
	if DisplayServer.get_name() != "headless":
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	await SceneFlow.return_to_menu()


func set_objective(text: String) -> void:
	if objective_label != null:
		objective_label.text = text


func set_beacons(lit_count: int, total: int = TOTAL_BEACONS) -> void:
	if beacons_label != null:
		beacons_label.text = "Beacons restored  %d / %d" % [lit_count, total]


func set_prompt(text: String, visible_now: bool) -> void:
	if _prompt_visible != visible_now:
		_prompt_visible = visible_now
		prompt_panel.visible = visible_now
	if visible_now and prompt_label.text != text:
		prompt_label.text = text


func set_clock(time_text: String, phase_text: String) -> void:
	if clock_label != null and clock_label.text != time_text:
		clock_label.text = time_text
	if phase_label != null and phase_label.text != phase_text:
		phase_label.text = phase_text


func show_toast(text: String, seconds: float = 4.5) -> void:
	if toast_label == null:
		return
	toast_label.text = text
	toast_label.modulate.a = 0.0
	if _toast_tween != null:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(toast_label, "modulate:a", 1.0, 0.35)
	_toast_tween.tween_interval(seconds)
	_toast_tween.tween_property(toast_label, "modulate:a", 0.0, 0.8)
