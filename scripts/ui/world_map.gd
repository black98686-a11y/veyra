class_name WorldMapPanel
extends Control
## Draws a simple top-down map of the world with player, beacons and villages.

signal closed

var player: Node3D
var beacons: Array = []
var villages: Array = []
var fast_travel_points: Array = []
var map_size: Vector2 = Vector2(400, 400)
var world_scale: float = 2.0
var fast_travel_callback: Callable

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

func _gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var center := map_size * 0.5
		var best_dist: float = 12.0
		var best_beacon = null
		for b in beacons:
			var bx: float = b.global_position.x if b is Node3D else 0.0
			var bz: float = b.global_position.z if b is Node3D else 0.0
			var pos: Vector2 = center + Vector2(bx, bz) / world_scale
			var d: float = pos.distance_to(event.position)
			if d < best_dist:
				best_dist = d
				best_beacon = b
		if best_beacon != null and (best_beacon.lit if best_beacon is Node3D and "lit" in best_beacon else false):
			if fast_travel_callback.is_valid():
				fast_travel_callback.call(best_beacon)
			close()

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, map_size), Color(0.1, 0.1, 0.15, 0.9))
	var center := map_size * 0.5
	for v in villages:
		var vx: float = v.x if v is Vector2 else (v.x if v.has("x") else 0.0)
		var vz: float = v.y if v is Vector2 else (v.z if v.has("z") else 0.0)
		var pos: Vector2 = center + Vector2(vx, vz) / world_scale
		draw_circle(pos, 6.0, Color(0.8, 0.6, 0.3))
	for ftp in fast_travel_points:
		var fx: float = ftp.x if ftp is Vector2 else (ftp.x if ftp.has("x") else 0.0)
		var fz: float = ftp.y if ftp is Vector2 else (ftp.z if ftp.has("z") else 0.0)
		var pos: Vector2 = center + Vector2(fx, fz) / world_scale
		draw_circle(pos, 5.0, Color(0.3, 0.9, 0.9))
	for b in beacons:
		var bx: float = b.global_position.x if b is Node3D else (b.x if b.has("x") else 0.0)
		var bz: float = b.global_position.z if b is Node3D else (b.z if b.has("z") else 0.0)
		var lit: bool = b.lit if b is Node3D and "lit" in b else (b.get("lit", false) if b.has_method("get") else false)
		var pos: Vector2 = center + Vector2(bx, bz) / world_scale
		var col := Color(1.0, 0.9, 0.4) if lit else Color(0.5, 0.5, 0.5)
		draw_circle(pos, 5.0, col)
	if player != null:
		var ppos: Vector2 = center + Vector2(player.global_position.x, player.global_position.z) / world_scale
		draw_circle(ppos, 4.0, Color(0.2, 0.8, 0.2))

func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		close()