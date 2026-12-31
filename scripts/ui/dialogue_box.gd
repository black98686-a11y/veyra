class_name DialogueBox
extends CanvasLayer
## Dialogue UI: speaker name, typed text, choices, skip/back.

signal choice_selected(index: int)
signal skipped
signal backed

var panel: PanelContainer
var speaker_label: Label
var text_label: Label
var choices_container: VBoxContainer
var skip_button: Button
var back_button: Button

var _typing: bool = false
var _full_text: String = ""
var _type_timer: float = 0.0
var _type_index: int = 0
var _choices: Array = []

func _ready() -> void:
	layer = 20
	_build()

func _build() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(900, 200)
	panel.position = Vector2(190, 480)
	panel.visible = false
	root.add_child(panel)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	panel.add_child(vbox)

	speaker_label = Label.new()
	speaker_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(speaker_label)

	text_label = Label.new()
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.custom_minimum_size = Vector2(860, 60)
	vbox.add_child(text_label)

	choices_container = VBoxContainer.new()
	choices_container.add_theme_constant_override("separation", 4)
	vbox.add_child(choices_container)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 12)
	vbox.add_child(btn_row)
	skip_button = Button.new()
	skip_button.text = "Skip"
	skip_button.pressed.connect(func() -> void: skipped.emit())
	btn_row.add_child(skip_button)
	back_button = Button.new()
	back_button.text = "Back"
	back_button.pressed.connect(func() -> void: backed.emit())
	btn_row.add_child(back_button)

	DialogueManager.dialogue_line.connect(_on_line)
	DialogueManager.dialogue_ended.connect(_on_ended)
	choice_selected.connect(func(idx: int) -> void: DialogueManager.choose(idx))
	skipped.connect(skip_typing)
	backed.connect(func() -> void: DialogueManager.end_dialogue())

func _on_line(speaker: String, text: String, choices: Array) -> void:
	panel.visible = true
	speaker_label.text = speaker
	_full_text = text
	_choices = choices
	text_label.text = ""
	_type_index = 0
	_typing = true
	_clear_choices()

func _process(delta: float) -> void:
	if _typing:
		_type_timer += delta
		if _type_timer >= 0.03:
			_type_timer = 0.0
			if _type_index < _full_text.length():
				_type_index += 1
				text_label.text = _full_text.substr(0, _type_index)
			else:
				_typing = false
				_show_choices()

func _show_choices() -> void:
	_clear_choices()
	for i in _choices.size():
		var c = _choices[i]
		var btn := Button.new()
		btn.text = c.get("text", "...")
		var idx := i
		btn.pressed.connect(func() -> void: choice_selected.emit(idx))
		choices_container.add_child(btn)

func _clear_choices() -> void:
	for child in choices_container.get_children():
		child.queue_free()

func _on_ended() -> void:
	panel.visible = false
	_clear_choices()

func skip_typing() -> void:
	if _typing:
		_typing = false
		text_label.text = _full_text
		_show_choices()

func _unhandled_input(event: InputEvent) -> void:
	if not panel.visible:
		return
	if event.is_action_pressed(&"ui_accept"):
		if _typing:
			skip_typing()
		elif _choices.is_empty():
			DialogueManager.end_dialogue()
		get_viewport().set_input_as_handled()
	if event.is_action_pressed(&"ui_cancel"):
		backed.emit()
		get_viewport().set_input_as_handled()
