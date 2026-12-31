class_name WorldMapPanel
extends Control
## Draws a simple top-down map of the world with player, beacons and villages.

signal closed

var player: Node3D
var beacons: Array = []
var villages: Array = []
var map_size: Vector2 = Vector2(400, 400)
var world_scale: float = 2.0

func _init() -> void:
	custom_minimum_size = map_size
	visible = false

func _ready() -> void:
	theme = VeyraTheme.build()

func open() -> void:
	visible = true

func close() -> void:
	visible = false
closed.emit()

func _process(_delta: float) -> void:
	if visible:
		queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, map_size), Color(0.1, 0.1, 0.15, 0.9))
	var center := map_size * 0.5
	for v in villages:
		var pos: Vector2 = center + Vector2(v.x, v.z) / world_scale
		draw_circle(pos, 6.0, Color(0.8, 0.6, 0.3))
	for b in beacons:
		var pos: Vector2 = center + Vector2(b.x, b.z) / world_scale
		var col := Color(1.0, 0.9, 0.4) if b.get("lit", false) else Color(0.5, 0.5, 0.5)
		draw_circle(pos, 5.0, col)
	if player != null:
		var ppos: Vector2 = center + Vector2(player.global_position.x, player.global_position.z) / world_scale
		draw_circle(ppos, 4.0, Color(0.2, 0.8, 0.2))

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()
