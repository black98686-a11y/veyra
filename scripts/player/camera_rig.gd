extends Node3D
class_name ThirdPersonCamera
## Orbiting third-person camera. Mouse look, gamepad right stick, spring-arm collision.

@export var target_path: NodePath
@export var follow_height: float = 1.45
@export var follow_smoothing: float = 14.0
@export_range(-80.0, 0.0, 0.5) var min_pitch_deg: float = -68.0
@export_range(0.0, 45.0, 0.5) var max_pitch_deg: float = 18.0
@export var start_yaw_deg: float = 0.0
@export var start_pitch_deg: float = -14.0
@export var field_of_view: float = 68.0
@export var shoulder_offset: Vector3 = Vector3(0.55, 0.0, 0.0)
@export var sprint_fov_boost: float = 6.0

var target: Node3D
var spring_arm: SpringArm3D
var camera: Camera3D

## Current orbit angles in radians. Yaw 0 looks north (-Z).
var yaw: float = 0.0
var pitch: float = deg_to_rad(-14.0)
## Set by the pause menu so mouse look stops while a menu is open.
var input_enabled: bool = true

var _mouse_captured: bool = false


func _ready() -> void:
	target = get_node_or_null(target_path) as Node3D
	if target == null:
		target = get_parent() as Node3D
	spring_arm = SpringArm3D.new()
	spring_arm.name = "SpringArm3D"
	spring_arm.spring_length = 5.6
	spring_arm.margin = 0.35
	spring_arm.collision_mask = 1
	spring_arm.position = shoulder_offset
	add_child(spring_arm)
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.fov = field_of_view
	camera.near = 0.08
	camera.far = 700.0
	camera.current = true
	spring_arm.add_child(camera)
	if target is CollisionObject3D:
		spring_arm.add_excluded_object((target as CollisionObject3D).get_rid())

	yaw = deg_to_rad(start_yaw_deg)
	pitch = deg_to_rad(start_pitch_deg)
	_follow(1.0, true)
	_apply_rotation()


## Makes this camera the active one (used when returning from menus).
func activate() -> void:
	if camera != null:
		camera.make_current()


func set_capture_mouse(capture: bool) -> void:
	_mouse_captured = capture
	if capture:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


## Turns the camera so it looks at a world point (used for the opening shot).
func look_toward_yaw(target_yaw: float) -> void:
	yaw = target_yaw
	_apply_rotation()


func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled or target == null:
		return
	if event is InputEventMouseMotion and (Input.mouse_mode == Input.MOUSE_MODE_CAPTURED or _mouse_captured):
		var motion := event as InputEventMouseMotion
		var sens: float = GameSettings.mouse_sensitivity
		yaw -= motion.relative.x * sens
		var pitch_delta: float = motion.relative.y * sens
		if GameSettings.invert_y:
			pitch_delta = -pitch_delta
		pitch -= pitch_delta
		_clamp_pitch()
		_apply_rotation()


func _process(delta: float) -> void:
	if target == null or not is_instance_valid(target):
		return
	# Gamepad right stick.
	if input_enabled and DisplayServer.get_name() != "headless":
		var look: Vector2 = GameInput.get_look_vector()
		if look.length() > 0.01:
			var sens: float = GameSettings.gamepad_sensitivity
			yaw -= look.x * sens * delta
			var pitch_delta: float = look.y * sens * delta
			if GameSettings.invert_y:
				pitch_delta = -pitch_delta
			pitch += pitch_delta
			_clamp_pitch()
	_follow(delta, false)
	_apply_rotation()
	# Sprint FOV kick.
	var sprinting: bool = false
	if target is LanternBearer:
		var lb := target as LanternBearer
		sprinting = lb.velocity.length() > 5.0 and Input.is_action_pressed(&"sprint")
	var target_fov: float = field_of_view + (sprint_fov_boost if sprinting else 0.0)
	camera.fov = lerpf(camera.fov, target_fov, 1.0 - exp(-8.0 * delta))
	# Camera shake (accessibility).
	if GameSettings.camera_shake:
		var shake: float = 0.0
		if target is LanternBearer:
			shake = (target as LanternBearer).velocity.length() * 0.002
		camera.h_offset = randf_range(-shake, shake)
		camera.v_offset = randf_range(-shake, shake)
	else:
		camera.h_offset = 0.0
		camera.v_offset = 0.0


func _follow(delta: float, snap: bool) -> void:
	var goal: Vector3 = target.global_position + Vector3(0.0, follow_height, 0.0)
	if snap:
		global_position = goal
	else:
		var weight: float = 1.0 - exp(-follow_smoothing * delta)
		global_position = global_position.lerp(goal, weight)


func _apply_rotation() -> void:
	rotation = Vector3(0.0, yaw, 0.0)
	if spring_arm != null:
		spring_arm.rotation = Vector3(pitch, 0.0, 0.0)


func _clamp_pitch() -> void:
	pitch = clampf(pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
