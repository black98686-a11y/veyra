class_name VeyraSaveSlotScreen
extends Control
## Three save slots. Used for New Game (pick slot) and Continue (pick newest).

signal slot_selected(slot: int)
signal closed

var _slots_container: VBoxContainer
var _status_label: Label
var _back_button: Button
var _mode: String = "new"

func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build()

func _ready() -> void:
	theme = VeyraTheme.build()

func _build() -> void:
	add_child(VeyraTheme.dim_layer(0.7))

	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.custom_minimum_size = Vector2(620.0, 0.0)
	add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 30)
	margin.add_theme_constant_override("margin_right", 30)
	margin.add_theme_constant_override("margin_top", 26)
	margin.add_theme_constant_override("margin_bottom", 26)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	margin.add_child(vbox)

	var title := VeyraTheme.label("SAVE SLOTS", 40, VeyraTheme.COLOR_GOLD_BRIGHT, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title)

	_status_label = VeyraTheme.label("", 20, VeyraTheme.COLOR_TEXT_DIM)
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(_status_label)

	_slots_container = VBoxContainer.new()
	_slots_container.add_theme_constant_override("separation", 10)
	vbox.add_child(_slots_container)

	for i in 3:
		_slots_container.add_child(_make_slot_button(i))

	var back_row := HBoxContainer.new()
	back_row.alignment = BoxContainer.ALIGNMENT_END
	vbox.add_child(back_row)
	_back_button = VeyraTheme.small_button("Back", 160.0)
	_back_button.pressed.connect(func() -> void: close())
	back_row.add_child(_back_button)

func _make_slot_button(slot: int) -> Button:
	var btn := VeyraTheme.menu_button("Slot %d" % (slot + 1), 560.0)
	btn.pressed.connect(func() -> void: _on_slot_pressed(slot))
	return btn

func open(mode: String = "new") -> void:
	_mode = mode
	visible = true
	_refresh()
	if _slots_container.get_child_count() > 0:
		_slots_container.get_child(0).grab_focus()

func close() -> void:
	if not visible:
		return
	visible = false
	AudioDirector.play_ui(&"ui_back", -6.0)
	closed.emit()

func _refresh() -> void:
	var sm = get_node_or_null("/root/SaveManager")
	for i in 3:
		var btn := _slots_container.get_child(i) as Button
		var data: Dictionary = {}
		if sm != null:
			data = sm.load_slot(i)
		var empty := data.is_empty()
		var play_time := float(data.get("play_time", data.get("playtime", 0.0)))
		var last_beacon := String(data.get("last_beacon", data.get("last_beacon_kindled", "")))
		if last_beacon.is_empty():
			var lit: Array = data.get("kindled_beacons", [])
			if lit.size() > 0:
				last_beacon = String(lit[lit.size() - 1])
		var coins := int(data.get("coins", 0))
		if coins == 0 and data.has("inventory"):
			var inv: Dictionary = data.get("inventory", {})
			var slots: Array = inv.get("slots", [])
			for s in slots:
				if String(s.get("id", s.get("item", ""))) == "coins":
					coins = int(s.get("count", 0))
		if empty:
			btn.text = "Slot %d  -  Empty" % (i + 1)
		else:
			btn.text = "Slot %d  -  Time %s  |  Last beacon: %s  |  Coins %d" % [i + 1, _format_time(play_time), last_beacon, coins]
		btn.disabled = false

func _on_slot_pressed(slot: int) -> void:
	AudioDirector.play_ui(&"ui_confirm", -5.0)
	slot_selected.emit(slot)

func _format_time(seconds: float) -> String:
	var total := int(seconds)
	var h := total / 3600
	var m := (total % 3600) / 60
	var s := total % 60
	return "%02d:%02d:%02d" % [h, m, s]

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
