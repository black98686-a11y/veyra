class_name VeyraHudBars
extends "res://scripts/ui/hud_quest.gd"
## Bar and flash concerns of the HUD (lantern fuel, hazard countdown, damage flash,
## toast and prompt), plus the per-frame update.


func _build_bars(root: Control) -> void:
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

	# Hazard label + bar.
	hazard_label = VeyraTheme.label("", 16, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	hazard_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hazard_label.position = Vector2(480, 590)
	hazard_label.custom_minimum_size = Vector2(320, 0)
	hazard_label.visible = false
	root.add_child(hazard_label)

	hazard_bar = ProgressBar.new()
	hazard_bar.custom_minimum_size = Vector2(200, 10)
	hazard_bar.max_value = 1.0
	hazard_bar.value = 0.0
	hazard_bar.show_percentage = false
	hazard_bar.position = Vector2(500, 615)
	hazard_bar.visible = false
	root.add_child(hazard_bar)

	# Damage flash overlay.
	damage_flash = ColorRect.new()
	damage_flash.name = "DamageFlash"
	damage_flash.color = Color(1.0, 0.2, 0.15, 0.0)
	damage_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	damage_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(damage_flash)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed(&"debug_toggle"):
		_debug_visible = not _debug_visible
		if debug_label != null:
			debug_label.visible = _debug_visible
	if _debug_visible and debug_label != null:
		var fps := Engine.get_frames_per_second()
		var frame_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
		debug_label.text = "FPS %d  Frame %.2f ms  Nodes %d" % [fps, frame_ms, get_tree().get_node_count()]
	# smooth countdown bar
	if _tracked_hazard != null and is_instance_valid(_tracked_hazard) and hazard_bar != null:
		var cd: float = float(_tracked_hazard.get("cooldown_time"))
		var timer: float = float(_tracked_hazard.get("_cycle_timer"))
		hazard_bar.value = (clampf(timer / cd, 0.0, 1.0) if cd > 0.0 else 0.0)
	elif _tracked_hazard != null:
		_tracked_hazard = null
		if hazard_bar != null:
			hazard_bar.visible = false


func set_prompt(text: String, visible_now: bool) -> void:
	if prompt_panel == null:
		return
	_prompt_visible = visible_now
	prompt_panel.visible = visible_now
	if visible_now:
		prompt_label.text = text


func set_hazard_text(text: String) -> void:
	if hazard_label != null:
		hazard_label.text = text


func set_hazard_visible(show: bool) -> void:
	if hazard_label != null:
		hazard_label.visible = show


func update_hazard_display(hazard: Node, distance: float, threshold: float = 4.0) -> void:
	if hazard_label == null:
		return
	if hazard == null or distance > threshold:
		_tracked_hazard = null
		hazard_label.visible = false
		if hazard_bar != null:
			hazard_bar.visible = false
		return
	var kind := "hazard"
	if hazard.get_script() != null:
		var sp: String = hazard.get_script().resource_path
		kind = sp.get_file().get_basename()
	var cue: float = 0.0
	if hazard.get("_cooldown") != null:
		cue = float(hazard.get("_cooldown"))
	hazard_label.text = "%s: %.1fs" % [kind, cue]
	hazard_label.visible = true
	_tracked_hazard = hazard
	if hazard_bar != null:
		hazard_bar.visible = true


func set_lantern_fuel(value: float, max_value: float = 100.0) -> void:
	if lantern_fuel_bar == null:
		return
	lantern_fuel_bar.max_value = max_value
	lantern_fuel_bar.value = clampf(value, 0.0, max_value)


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


func show_damage_flash(intensity: float = 0.6) -> void:
	if damage_flash == null:
		return
	damage_flash.color = Color(1.0, 0.2, 0.15, intensity)
	if _damage_tween != null and _damage_tween.is_valid():
		_damage_tween.kill()
	_damage_tween = create_tween()
	_damage_tween.tween_property(damage_flash, "color:a", 0.0, 0.4)
