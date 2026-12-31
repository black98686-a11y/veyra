class_name VeyraHud
extends CanvasLayer
## In-game HUD: quest card, beacon counter, clock, interaction prompt, toasts and
## the pause overlay. Runs with PROCESS_MODE_ALWAYS so pause input still works.

signal pause_changed(paused: bool)

const TOTAL_BEACONS: int = 5

var objective_label: Label
var beacons_label: Label
var clock_label: Label
var compass_label: Label
var phase_label: Label
var prompt_panel: PanelContainer
var prompt_label: Label
var toast_label: Label
var hint_label: Label
var quest_tracker_label: Label
var pause_menu: VeyraPauseMenu

# Stage 9 polish
var lantern_fuel_bar: ProgressBar
var coin_label: Label
var beacon_progress: ProgressBar
var damage_flash: ColorRect

var debug_label: Label
var _debug_visible: bool = false
var is_paused: bool = false
var _toast_tween: Tween
var _prompt_visible: bool = false
var _damage_tween: Tween


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build()
	if has_node("/root/QuestManager"):
		var qm = get_node("/root/QuestManager")
		qm.quest_started.connect(func(qid: String) -> void: _refresh_tracker())
		qm.quest_completed.connect(func(qid: String) -> void: _refresh_tracker())
		qm.objective_updated.connect(func(qid: String, oid: String) -> void: _refresh_tracker())
	_refresh_tracker()


func _build() -> void:
	var root := Control.new()
	root.name = "HudRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = VeyraTheme.build()
	add_child(root)

	var quest_card := PanelContainer.new()
	quest_card.name = "QuestCard"
	quest_card.custom_minimum_size = Vector2(300, 0)
	quest_card.position = Vector2(20, 20)
	var quest_vbox := VBoxContainer.new()
	quest_vbox.add_theme_constant_override("separation", 4)
	quest_card.add_child(quest_vbox)
	var title := VeyraTheme.label("QUEST", 14, VeyraTheme.COLOR_GOLD_BRIGHT)
	quest_vbox.add_child(title)
	objective_label = VeyraTheme.label("", 16, VeyraTheme.COLOR_TEXT, true)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.custom_minimum_size = Vector2(280, 0)
	quest_vbox.add_child(objective_label)
	root.add_child(quest_card)

	# Lantern fuel bar (bottom-left).
	var fuel_card := PanelContainer.new()
	fuel_card.name = "FuelCard"
	fuel_card.custom_minimum_size = Vector2(220, 0)
	fuel_card.position = Vector2(20, 640)
	var fuel_vbox := VBoxContainer.new()
	fuel_vbox.add_theme_constant_override("separation", 2)
	fuel_card.add_child(fuel_vbox)
	fuel_vbox.add_child(VeyraTheme.label("LANTERN FUEL", 12, VeyraTheme.COLOR_GOLD_BRIGHT))
	lantern_fuel_bar = ProgressBar.new()
	lantern_fuel_bar.custom_minimum_size = Vector2(200, 16)
	lantern_fuel_bar.max_value = 100.0
	lantern_fuel_bar.value = 100.0
	lantern_fuel_bar.show_percentage = false
	fuel_vbox.add_child(lantern_fuel_bar)
	root.add_child(fuel_card)

	# Coin count (top-right under beacon card).
	var coin_card := PanelContainer.new()
	coin_card.name = "CoinCard"
	coin_card.custom_minimum_size = Vector2(120, 0)
	coin_card.position = Vector2(1080, 110)
	var coin_vbox := VBoxContainer.new()
	coin_vbox.add_theme_constant_override("separation", 2)
	coin_card.add_child(coin_vbox)
	coin_vbox.add_child(VeyraTheme.label("COINS", 12, VeyraTheme.COLOR_GOLD_BRIGHT))
	coin_label = VeyraTheme.label("0", 22, VeyraTheme.COLOR_GOLD, true)
	coin_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	coin_vbox.add_child(coin_label)
	root.add_child(coin_card)

	# Beacon progress bar (center top).
	var beacon_card := PanelContainer.new()
	beacon_card.name = "BeaconCard"
	beacon_card.custom_minimum_size = Vector2(200, 0)
	beacon_card.position = Vector2(540, 20)
	var beacon_vbox := VBoxContainer.new()
	beacon_vbox.add_theme_constant_override("separation", 4)
	beacon_card.add_child(beacon_vbox)
	var beacon_title := VeyraTheme.label("BEACONS", 14, VeyraTheme.COLOR_GOLD_BRIGHT)
	beacon_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	beacon_vbox.add_child(beacon_title)
	beacons_label = VeyraTheme.label("0 / 5", 28, VeyraTheme.COLOR_TEXT, true)
	beacons_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	beacon_vbox.add_child(beacons_label)
	beacon_progress = ProgressBar.new()
	beacon_progress.custom_minimum_size = Vector2(180, 10)
	beacon_progress.max_value = 5.0
	beacon_progress.value = 0.0
	beacon_progress.show_percentage = false
	beacon_vbox.add_child(beacon_progress)
	root.add_child(beacon_card)

	var clock_card := PanelContainer.new()
	clock_card.name = "ClockCard"
	clock_card.custom_minimum_size = Vector2(160, 0)
	clock_card.position = Vector2(560, 90)
	var clock_vbox := VBoxContainer.new()
	clock_vbox.add_theme_constant_override("separation", 2)
	clock_card.add_child(clock_vbox)
	var clock_title := VeyraTheme.label("TIME", 14, VeyraTheme.COLOR_GOLD_BRIGHT)
	clock_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_vbox.add_child(clock_title)
	var clock_rows := HBoxContainer.new()
	clock_rows.alignment = BoxContainer.ALIGNMENT_CENTER
	clock_rows.add_theme_constant_override("separation", 12)
	clock_vbox.add_child(clock_rows)
	clock_label = VeyraTheme.label("17:00", 40, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_rows.add_child(clock_label)
	compass_label = VeyraTheme.label("N", 24, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	compass_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_rows.add_child(compass_label)
	phase_label = VeyraTheme.label("Day", 14, VeyraTheme.COLOR_TEXT)
	phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	clock_vbox.add_child(phase_label)
	root.add_child(clock_card)

	prompt_panel = PanelContainer.new()
	prompt_panel.name = "PromptPanel"
	prompt_panel.custom_minimum_size = Vector2(320, 0)
	prompt_panel.position = Vector2(480, 620)
	prompt_panel.visible = false
	var prompt_margin := MarginContainer.new()
	prompt_margin.add_theme_constant_override("margin_left", 12)
	prompt_margin.add_theme_constant_override("margin_right", 12)
	prompt_margin.add_theme_constant_override("margin_top", 8)
	prompt_margin.add_theme_constant_override("margin_bottom", 8)
	prompt_panel.add_child(prompt_margin)
	prompt_label = VeyraTheme.label("", 18, VeyraTheme.COLOR_TEXT, true)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_margin.add_child(prompt_label)
	root.add_child(prompt_panel)

	toast_label = VeyraTheme.label("", 16, VeyraTheme.COLOR_TEXT)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.position = Vector2(320, 560)
	toast_label.custom_minimum_size = Vector2(640, 0)
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_label.visible = false
	root.add_child(toast_label)

	quest_tracker_label = VeyraTheme.label("", 12, VeyraTheme.COLOR_TEXT_DIM)
	quest_tracker_label.position = Vector2(900, 620)
	quest_tracker_label.custom_minimum_size = Vector2(360, 0)
	quest_tracker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(quest_tracker_label)

	debug_label = VeyraTheme.label("", 14, VeyraTheme.COLOR_TEXT_DIM)
	debug_label.position = Vector2(20, 60)
	debug_label.visible = false
	root.add_child(debug_label)

	hint_label = VeyraTheme.label("WASD move  |  Shift sprint  |  Space jump  |  E interact  |  M map", 12, VeyraTheme.COLOR_TEXT_DIM)
	hint_label.position = Vector2(20, 690)
	root.add_child(hint_label)

	# Damage flash overlay.
	damage_flash = ColorRect.new()
	damage_flash.name = "DamageFlash"
	damage_flash.color = Color(1.0, 0.2, 0.15, 0.0)
	damage_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	damage_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(damage_flash)

	pause_menu = VeyraPauseMenu.new()
	pause_menu.visible = false
	add_child(pause_menu)
	pause_menu.resume_requested.connect(func() -> void: set_paused(false))


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed(&"debug_toggle"):
		_debug_visible = not _debug_visible
		if debug_label != null:
			debug_label.visible = _debug_visible
	if _debug_visible and debug_label != null:
		var fps := Engine.get_frames_per_second()
		var frame_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		debug_label.text = "FPS %d  Frame %.2f ms  Nodes %d" % [fps, frame_ms, get_tree().get_node_count()]


func set_paused(paused: bool) -> void:
	if is_paused == paused:
		return
	is_paused = paused
	if paused:
		get_tree().paused = true
		pause_menu.visible = true
		pause_menu.grab_focus()
	else:
		get_tree().paused = false
		pause_menu.visible = false
		pause_menu.release_focus()
	pause_changed.emit(paused)


func set_objective(text: String) -> void:
	if objective_label != null:
		objective_label.text = text


func set_beacons(lit_count: int, total: int = TOTAL_BEACONS) -> void:
	if beacons_label != null:
		beacons_label.text = "%d / %d" % [lit_count, total]
	if beacon_progress != null:
		beacon_progress.max_value = float(total)
		beacon_progress.value = float(lit_count)


func set_prompt(text: String, visible_now: bool) -> void:
	if prompt_panel == null:
		return
	_prompt_visible = visible_now
	prompt_panel.visible = visible_now
	if visible_now:
		prompt_label.text = text


func set_clock(time_text: String, phase_text: String) -> void:
	if clock_label != null and clock_label.text != time_text:
		clock_label.text = time_text
	if phase_label != null and phase_label.text != phase_text:
		phase_label.text = phase_text


func set_compass(yaw_rad: float) -> void:
	if compass_label == null:
		return
	var deg: float = rad_to_deg(yaw_rad)
	var dirs: Array[String] = ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	var idx: int = int(round(deg / 45.0)) % 8
	if idx < 0:
		idx += 8
	var text: String = dirs[idx]
	if compass_label.text != text:
		compass_label.text = text


func _refresh_tracker() -> void:
	if quest_tracker_label == null:
		return
	var qm = get_node_or_null("/root/QuestManager")
	if qm == null:
		quest_tracker_label.text = ""
		return
	var lines: Array[String] = []
	for qid in qm.active_quests.keys():
		var q = qm.quests.get(qid, {})
		lines.append(q.get("title", qid))
		for obj in qm.get_active_objectives(qid):
			if not obj.get("done", false):
				lines.append("  - " + obj.get("text", ""))
	quest_tracker_label.text = "\n".join(lines)


func show_toast(text: String, duration: float = 3.0) -> void:
	if toast_label == null:
		return
	toast_label.text = text
	toast_label.visible = true
	if _toast_tween != null and _toast_tween.is_valid():
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_interval(duration)
	_toast_tween.tween_callback(func() -> void: toast_label.visible = false)


func set_lantern_fuel(value: float, max_value: float = 100.0) -> void:
	if lantern_fuel_bar == null:
		return
	lantern_fuel_bar.max_value = max_value
	lantern_fuel_bar.value = clampf(value, 0.0, max_value)


func set_coins(count: int) -> void:
	if coin_label != null:
		coin_label.text = str(count)


func show_damage_flash(intensity: float = 0.6) -> void:
	if damage_flash == null:
		return
	damage_flash.color = Color(1.0, 0.2, 0.15, intensity)
	if _damage_tween != null and _damage_tween.is_valid():
		_damage_tween.kill()
	_damage_tween = create_tween()
	_damage_tween.tween_property(damage_flash, "color:a", 0.0, 0.4)
