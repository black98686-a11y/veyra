class_name WorldMapPanel
extends PanelContainer
## Minimal world map showing the player and beacon sites.

signal closed

func _init() -> void:
	custom_minimum_size = Vector2(400, 400)
	visible = false

func _ready() -> void:
	theme = VeyraTheme.build()

func open() -> void:
	visible = true

func close() -> void:
	visible = false
closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
